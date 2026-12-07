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
2. Lancia su Supabase la parte nuova di `supabase/schema.sql`: funzione `delete_my_account()` e i piani aggiornati (`Plus` mensile + annuale, con funzioni reali in italiano). Sul DB di produzione fai un `UPDATE` a mano invece di rieseguire l'`INSERT`.
3. Imposta gli ID prezzo veri in `StripePrices` oppure, meglio, passa a RevenueCat (sezione 4).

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

Sbloccare funzioni nell'app con un pagamento Stripe viola Play Payments Policy e App Store 3.1.1. Dentro gli store servono Google Play Billing e StoreKit (il piano è nella sezione 4). Eccezioni, se ti servono: link esterno al pagamento sullo storefront USA dell'App Store (dopo la sentenza Epic del 2025), condizioni alternative UE (DMA) per l'App Store e fatturazione alternativa di Play nello SEE. Tutte e tre hanno commissioni e requisiti di UI precisi.

Inoltre oggi il controllo "solo Premium importa i canali" è **solo lato client**: chi modifica l'app lo aggira. Va spostato sul server (Edge Function o RLS che legge `users.subscription_type`).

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

- L'informativa privacy e i termini sul sito dicono che l'app è gratuita e senza pagamenti (commit `a21fb92`). Con gli abbonamenti vanno aggiornati: chi incassa (Google/Apple o Stripe), quali dati (ID acquisto, stato abbonamento), per quanto tempo.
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
- Dipendenze: 59 pacchetti hanno versioni più nuove. `flutter_stripe` resta inizializzato in `main.dart` ma il checkout passa dal browser: se resti su Stripe-web puoi toglierlo (APK più leggero, meno permessi).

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

## 4. Come implementare gli abbonamenti

### 4.1 Architettura consigliata

```
 App (Flutter)                RevenueCat                  Supabase
 ─────────────                ──────────                  ────────
 purchases_flutter  ──────►  Play Billing / StoreKit
   logIn(supabaseUserId)      valida le ricevute
   getOfferings()             gestisce rinnovi,
   purchasePackage()          rimborsi, prove
   restorePurchases()               │
        ▲                           │ webhook
        │ CustomerInfo              ▼
        │ (UI immediata)      Edge Function  ─────────►  users.subscription_type
        │                     revenuecat-webhook          users.current_period_end
        └──────────────────── RLS / Edge Functions leggono da qui (fonte di verità)
```

Perché RevenueCat e non `in_app_purchase` diretto: con il pacchetto ufficiale dovresti scrivere tu la validazione delle ricevute di Google e Apple, le notifiche server-to-server (RTDN / App Store Server Notifications), rinnovi, periodi di grazia, rimborsi e ripristino. RevenueCat è gratis fino a 2.500 $ di ricavi mensili e può gestire anche Stripe, così web e store finiscono nello stesso "entitlement".

### 4.2 Passi

**Negli store**
1. Play Console → Monetizza → Abbonamenti: `plus` con due piani base, `monthly` e `yearly` (eventuale prova gratuita come offerta).
2. App Store Connect → Abbonamenti: gruppo "Videospot Plus" con `plus_monthly` e `plus_yearly`. Compila il contratto Paid Apps e i dati fiscali e bancari.
3. Collega le service account (Play) e la chiave In-App Purchase (Apple) in RevenueCat.

**In RevenueCat**
4. Entitlement `plus`; offering `default` con i pacchetti `$rc_monthly` e `$rc_annual` collegati ai prodotti dei due store.
5. Webhook verso `https://<progetto>.supabase.co/functions/v1/revenuecat-webhook` con un header `Authorization` segreto.

**Nell'app**
6. `flutter pub add purchases_flutter`, poi inizializza in `main.dart`:

```dart
await Purchases.configure(
  PurchasesConfiguration(Platform.isIOS
      ? const String.fromEnvironment('RC_IOS_KEY')
      : const String.fromEnvironment('RC_ANDROID_KEY')),
);
```

7. Dopo il login collega l'utente Supabase, così webhook e DB parlano dello stesso ID (in `CurrentUserController.build`, e `Purchases.logOut()` in `signOut`):

```dart
await Purchases.logIn(session.user.id);
```

8. Sostituisci `StripeService` con un `PurchasesService` e fai leggere al paywall le offerte dallo store, non dal DB. I prezzi vanno mostrati come li restituisce lo store (`priceString`, già nella valuta e nel formato del paese):

```dart
final offerings = await Purchases.getOfferings();
final packages = offerings.current?.availablePackages ?? [];
// package.storeProduct.priceString  → "4,99 €"
// package.packageType               → PackageType.monthly / annual

Future<bool> buy(Package p) async {
  try {
    final result = await Purchases.purchasePackage(p);
    return result.customerInfo.entitlements.active.containsKey('plus');
  } on PlatformException catch (e) {
    if (PurchasesErrorHelper.getErrorCode(e) ==
        PurchasesErrorCode.purchaseCancelledError) return false;
    rethrow;
  }
}

Future<bool> restore() async =>
    (await Purchases.restorePurchases()).entitlements.active.containsKey('plus');
```

   `PremiumScreen` è già pronta: basta sostituire `_subscribe`, prendere i piani dalle `Package` invece che da `subscriptionProvider` e aggiungere il tasto "Ripristina acquisti" in alto a destra.

9. Per una UI immediata ascolta `Purchases.addCustomerInfoUpdateListener` e fai `ref.invalidate(currentUserProvider)`. Per sbloccare le funzioni, però, fidati del DB aggiornato dal webhook.

**Su Supabase**
10. Edge Function `revenuecat-webhook`, sullo stesso schema di `stripe-webhook`:

```ts
serve(async (req) => {
  if (req.headers.get("Authorization") !== `Bearer ${Deno.env.get("RC_WEBHOOK_SECRET")}`)
    return new Response("unauthorized", { status: 401 });
  const { event } = await req.json();
  const active = ["INITIAL_PURCHASE", "RENEWAL", "PRODUCT_CHANGE", "UNCANCELLATION"]
    .includes(event.type);
  const ended = ["EXPIRATION"].includes(event.type);
  if (!active && !ended) return new Response("ignored");
  await supabase.from("users").update({
    subscription_type: active ? "premium" : "free",
    current_period_end: event.expiration_at_ms
      ? new Date(event.expiration_at_ms).toISOString() : null,
  }).eq("id", event.app_user_id);
  return new Response("ok");
});
```

   `CANCELLATION` non revoca subito l'accesso: l'utente resta Plus fino a `EXPIRATION`.
11. Sposta il controllo "import canale solo Plus" sul server: un'Edge Function `import-channel` che legge `users.subscription_type` prima di inserire i video.

**Test**
12. Play: tester di licenza e la traccia di test interno. Apple: file di configurazione StoreKit in Xcode, poi utenti Sandbox. Prova acquisto, rinnovo accelerato, disdetta, rimborso, ripristino su un secondo dispositivo, cambio piano mensile ↔ annuale.

### 4.3 Requisiti di UI già coperti dal nuovo paywall

- Prezzo e periodo accanto al tasto ("Abbonati a 39,99 € all'anno").
- Testo sul rinnovo automatico e sulla possibilità di disdire.
- Link a Termini e Privacy.
- Nessuna funzione promessa che non esista (feature lette dal DB, seed corretto).

Mancano ancora (arrivano con RevenueCat): "Ripristina acquisti", "Gestisci abbonamento" e la descrizione della prova gratuita, se la attivi ("7 giorni gratis, poi 39,99 € all'anno").

---

## 5. Ordine consigliato

1. Decidi la questione YouTube (2.1): cambia cosa ha senso fare dopo.
2. Se resti su YouTube: distribuisci l'APK fuori dagli store, tieni Stripe e sposta il gating sul server.
3. Se vai sugli store con contenuti consentiti: RevenueCat (sez. 4), Sign in with Apple, progetto iOS, firma Android e targetSdk, moduli privacy, poi le schede store.
4. In parallelo: crash reporting, CI e test di base.
