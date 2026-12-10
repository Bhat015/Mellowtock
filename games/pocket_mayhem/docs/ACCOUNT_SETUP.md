# Pocket Mayhem — Account Setup

Updated 10 December 2026: the owner's older personal Play account is restored,
identity verified and account Policy status clear. Use that account for a fresh
Pocket Mayhem app, package `com.mellowtock.games.pocketmayhem`, launch version `1.0.0+5`.
The newer account's existing draft and the older apps remain untouched. AdMob
payments are complete, high-engagement ads are off and a consent draft is saved.
The Firebase website is live. The owner chose an ad-free first release for ages
6 and up. Ads, purchases, Blaze-backed verification and merchant setup are
deferred to a later update; the purchase backend is not deployed. Follow the current [Play Console handoff](PLAY_CONSOLE_HANDOFF.md).
The signup walkthrough below is historical reference, not a request to create
another account.

## Owner decisions

The user selected **MellowtockGames** as the exact public developer name after
Play reported that the spaced name was unavailable. The selected domain is
**mellowtock.com**, but its purchase/connection remains unconfirmed. The owner
is an individual resident in India, without a registered company.

On 9 December, an exact-name web screen found no obvious matching game/studio, and the [Verisign .com registry lookup](https://rdap.verisign.com/com/v1/domain/mellowtock.com) returned HTTP 404 (no registration record). This is a preliminary screen, not trademark clearance or a reservation. The registrar must confirm availability and price at checkout.

Use one publisher account for the game portfolio. Personal accounts support monetization and app management; a D-U-N-S number is not required for this account type. [Account types](https://support.google.com/googleplay/android-developer/answer/13634885).

| Field | Intended value |
| --- | --- |
| Public developer name | MellowtockGames |
| Developer account type | Personal |
| Country | India |
| Legal/payment-profile name | Owner's full legal name, matching verification documents |
| Legal address | Owner's real, verifiable address |
| Public developer email | `ganeshbhat051@gmail.com`, the approved current support address |
| Future domain email | `support@mellowtock.com`, only after it can receive and send mail |
| Current website | `https://mellowtock.web.app`, live and verified |
| Permanent game package | `com.mellowtock.games.pocketmayhem` |

The unpublished prototype package was migrated to `com.mellowtock.games.pocketmayhem`. Buying a domain does not create mailboxes or a website automatically.

## Domain and Google login

Use a durable Google account owned by the individual; a dedicated publisher Gmail account is a practical choice. Enable two-step verification and recovery methods. Paid Google Workspace is not needed for this setup.

Recommended registrar: [Cloudflare Registrar](https://www.cloudflare.com/domains/). Search for `mellowtock.com`, review the first-year and renewal totals, choose the registration term, enter accurate personal contact details and complete the purchase. Organization is optional for this .com registration. Complete registrant-email verification. Cloudflare domains use Cloudflare nameservers; website hosting can be chosen separately. [Registration instructions](https://developers.cloudflare.com/registrar/get-started/register-domain/).

Plan one shared studio site with individual game pages, support, privacy/terms pages and a root `app-ads.txt` for advertising setup. These destinations are live at `https://mellowtock.web.app`; the seller declaration is published at `/app-ads.txt`.

## Public information to understand before registration

The studio name is separate from the verified legal identity. Google displays the individual developer's legal name, country and developer email. Monetizing on Google Play also makes the full address public. A public brand name does not conceal those details. [Google's disclosure rules](https://support.google.com/googleplay/android-developer/answer/13628312?hl=en).

## Play Console

1. Open [Play Console registration](https://play.google.com/console/signup) with the Google account that should own the app.
2. Choose **Personal**, with **India** as the country and **MellowtockGames** as the public developer name. Put the owner's real identity in legal/payment fields.
3. Complete Google's agreement, payment, identity/contact, and device checks. The listed fee is **US$25 once**. [Official signup guide](https://support.google.com/googleplay/android-developer/answer/6112435?hl=en).
4. Complete the dashboard verification tasks using the documents Google accepts for India. The legal name/address must match the linked individual payments profile. Follow the exact requested document list. [Identity verification](https://support.google.com/googleplay/android-developer/answer/10841920?hl=en).
5. For device verification, open the Home task, scan its QR code and sign in to the Play Console mobile app as the owner. Use a non-rooted physical Android device running Android 10 or newer. [Device verification](https://support.google.com/googleplay/android-developer/answer/14316361).

Registration may ask about prior Play Console experience, other accounts and planned apps. Answer truthfully; no previous publishing experience is required. Choose games and intended ads/in-app purchases where those questions appear. Do not invent a publishing history or an arbitrary app-count forecast.

### Trader declaration

New accounts must now declare trader status during creation. Personal account type does not imply non-trader status: Google includes intended regular commercial ad/IAP revenue among trader indicators. For the proposed commercial portfolio distributed in the EEA/UK, Trader is the likely fit; the owner must assess their actual plans. Google permits a non-trader declaration if apps are not distributed in those regions. Personal traders must provide a public phone number/address, with expanded public display described from 1 March 2027. [Official trader guidance](https://support.google.com/googleplay/android-developer/answer/17594752?hl=en).

A **personal** account created after 13 November 2023 currently needs **12 testers continuously opted in for 14 days** in a closed test before applying for production access. Internal testing alone does not satisfy this gate; Google then assesses the production-access application. This specific gate does not apply to the restored 2020/2021 account selected here. [Official testing requirements](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en).

The Play account is verified; app creation is the next Console step. Use permanent package `com.mellowtock.games.pocketmayhem`, launch version `1.0.0+5`. Signed Android AAB/APK builds, actual gameplay captures and listing material are prepared. Confirm the display name, support email, countries and audience before upload, then complete the required declarations and testing. The old unpublished prototype used a different package and Android data sandbox.

## One-time Remove Ads

For this India-based individual, merchant payments are a separate setup step from developer registration. Google provides an Individual BillDesk route for people without a registered business. New India merchants must complete BillDesk KYC before selling paid apps or in-app purchases outside India. Begin from the verification banner in Play Console's payments area. Resolve applicable tax details during merchant setup; personal account status does not establish a tax exemption. [India merchant guidance](https://support.google.com/paymentscenter/answer/7421525?hl=en).

After app/payment setup, open **Monetize with Play → Products → One-time products**. Create the permanent Remove Ads product with a **Buy** option and regional prices/availability. The app treats it as nonconsumable, not a rental or subscription. Configure and test it before enabling sales. [Google's product setup](https://support.google.com/googleplay/android-developer/answer/16430488?hl=en).

The verifier must check this exact product and package against Google. Product creation alone does not make billing ready. See [Monetization and release](MONETIZATION_AND_RELEASE.md) for the server contract and tests.

## AdMob

1. Open [AdMob](https://admob.google.com/) using the intended publisher account. Follow Google's existing-account instructions if the owner already uses AdSense or another publisher product.
2. Complete country, identity/contact, and payment-profile setup. Choose the country accurately; Google says it cannot later be changed. [Official signup](https://support.google.com/admob/answer/7356219?hl=en).
3. Add Pocket Mayhem as an **Android app not yet listed in a store**. Later link its public store listing and complete readiness review. [Add an unpublished app](https://support.google.com/admob/answer/9989980?hl=en).
4. Create an ordinary **Interstitial** unit for the post-completion transition. Retain the app ID and ad-unit ID separately. [Create an interstitial unit](https://support.google.com/admob/answer/7311435).
5. Configure applicable **Privacy & messaging** messages and complete app verification/readiness steps. UMP uses the configured app ID and current consent state. [Official UMP setup](https://developers.google.com/admob/flutter/privacy).

Use official test ads during development. Production ads stay off until accounts, consent, a functioning Remove Ads path, and native acceptance tests are ready.

## Integration information

| Item | Needed configuration or decision |
| --- | --- |
| Play | Verified personal account; create the app with `com.mellowtock.games.pocketmayhem`. |
| Remove Ads | Create `pocket_mayhem_remove_ads`; configure regional prices and availability. |
| AdMob | IDs are recorded in `config/android.pending.json`; publish consent and complete app readiness checks. |
| Public destinations | Approved support email and live `https://mellowtock.web.app` pages; use them in the app listing. |
| Backend | Implemented in `services/purchase_verifier`; deploy it and authorize server-side Play API access. |
| Testers | Closed-test group if the account requires it. |

Complete sign-in, verification, payment details, and agreements in Google's interfaces. Passwords, one-time codes, card details, signing passwords, and service-account private keys are not needed in chat or source files. Use role-based access or secure local configuration when implementation needs access.

No Firebase project or paid plan is needed to play. Verifier hosting is a later concrete setup step. iOS enrollment can follow Android evidence and the decision to launch there.

## Order of work

Create the Play app/testing track → configure the one-time product and applicable merchant setup → deploy and authorize the implemented verifier → publish consent and finish AdMob readiness → run native ad/purchase tests → validate the commercial release configuration → complete required testing and store review.

The owner subsequently authorized full development before further Play app setup. That software milestone is complete and locally verified; the remaining work above is store, service and device acceptance. Play account verification and AdMob payments are confirmed complete. App/product creation, commercial deployment and custom-domain purchase are not claimed as complete.
