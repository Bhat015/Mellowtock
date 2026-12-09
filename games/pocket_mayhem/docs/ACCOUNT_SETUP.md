# Pocket Mayhem — Account Setup

Official guidance checked on 9 December 2026. Play Console, AdMob and domain registration are not yet confirmed complete.

## Owner decisions

The user selected **Mellowtock Games** as the umbrella publisher brand and **mellowtock.com** as the domain to register. The user confirmed they will register as an individual resident in India, without a registered company. The next gameplay milestone follows this account-setup step, as requested.

On 9 December, an exact-name web screen found no obvious matching game/studio, and the [Verisign .com registry lookup](https://rdap.verisign.com/com/v1/domain/mellowtock.com) returned HTTP 404 (no registration record). This is a preliminary screen, not trademark clearance or a reservation. The registrar must confirm availability and price at checkout.

Use one publisher account for the game portfolio. Personal accounts support monetization and app management; a D-U-N-S number is not required for this account type. [Account types](https://support.google.com/googleplay/android-developer/answer/13634885).

| Field | Intended value |
| --- | --- |
| Public developer name | Mellowtock Games |
| Developer account type | Personal |
| Country | India |
| Legal/payment-profile name | Owner's full legal name, matching verification documents |
| Legal address | Owner's real, verifiable address |
| Public developer email | A functioning support mailbox; use a working Gmail address until domain mail is configured |
| Future domain email | `support@mellowtock.com`, only after it can receive and send mail |
| Planned website | `https://mellowtock.com`, after domain registration and site deployment |
| Planned package prefix | `com.mellowtock`, subject to confirming domain ownership before first store upload |

The current preview still uses `com.pocketmayhem.pocket_mayhem`; no app identifier has been changed. Buying a domain does not create mailboxes or a website automatically.

## Domain and Google login

Use a durable Google account owned by the individual; a dedicated publisher Gmail account is a practical choice. Enable two-step verification and recovery methods. Paid Google Workspace is not needed for this setup.

Recommended registrar: [Cloudflare Registrar](https://www.cloudflare.com/domains/). Search for `mellowtock.com`, review the first-year and renewal totals, choose the registration term, enter accurate personal contact details and complete the purchase. Organization is optional for this .com registration. Complete registrant-email verification. Cloudflare domains use Cloudflare nameservers; website hosting can be chosen separately. [Registration instructions](https://developers.cloudflare.com/registrar/get-started/register-domain/).

Plan one shared studio site with individual game pages, support, privacy/terms pages and a root `app-ads.txt` for advertising setup. These destinations are planned, not live.

## Public information to understand before registration

The studio name is separate from the verified legal identity. Google displays the individual developer's legal name, country and developer email. Monetizing on Google Play also makes the full address public. A public brand name does not conceal those details. [Google's disclosure rules](https://support.google.com/googleplay/android-developer/answer/13628312?hl=en).

## Play Console

1. Open [Play Console registration](https://play.google.com/console/signup) with the Google account that should own the app.
2. Choose **Personal**, with **India** as the country and **Mellowtock Games** as the public developer name. Put the owner's real identity in legal/payment fields.
3. Complete Google's agreement, payment, identity/contact, and device checks. The listed fee is **US$25 once**. [Official signup guide](https://support.google.com/googleplay/android-developer/answer/6112435?hl=en).
4. Complete the dashboard verification tasks using the documents Google accepts for India. The legal name/address must match the linked individual payments profile. Follow the exact requested document list. [Identity verification](https://support.google.com/googleplay/android-developer/answer/10841920?hl=en).
5. For device verification, open the Home task, scan its QR code and sign in to the Play Console mobile app as the owner. Use a non-rooted physical Android device running Android 10 or newer. [Device verification](https://support.google.com/googleplay/android-developer/answer/14316361).

Registration may ask about prior Play Console experience, other accounts and planned apps. Answer truthfully; no previous publishing experience is required. Choose games and intended ads/in-app purchases where those questions appear. Do not invent a publishing history or an arbitrary app-count forecast.

### Trader declaration

New accounts must now declare trader status during creation. Personal account type does not imply non-trader status: Google includes intended regular commercial ad/IAP revenue among trader indicators. For the proposed commercial portfolio distributed in the EEA/UK, Trader is the likely fit; the owner must assess their actual plans. Google permits a non-trader declaration if apps are not distributed in those regions. Personal traders must provide a public phone number/address, with expanded public display described from 1 March 2027. [Official trader guidance](https://support.google.com/googleplay/android-developer/answer/17594752?hl=en).

A new **personal** account currently needs **12 testers continuously opted in for 14 days** in a closed test before applying for production access. Internal testing alone does not satisfy this gate; Google then assesses the production-access application. This is an external dependency independent of coding speed. [Official testing requirements](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en).

Create the app entry when the account is ready. Confirm package identity, display name, support email, countries, and audience before the first upload. The development package is `com.pocketmayhem.pocket_mayhem`. The project will prepare the signed App Bundle, actual screenshots, descriptions, and technical declarations during release work.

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
| Play | Account type/status, chosen app/package identity. |
| Remove Ads | Product ID, regional prices, availability status. |
| AdMob | Android app ID (`~`) and interstitial unit ID (`/`). |
| Public destinations | Support email, privacy-policy URL, developer website if used. |
| Backend | Hosting project and deployed HTTPS verifier endpoint once implemented. |
| Testers | Closed-test group if the account requires it. |

Complete sign-in, verification, payment details, and agreements in Google's interfaces. Passwords, one-time codes, card details, signing passwords, and service-account private keys are not needed in chat or source files. Use role-based access or secure local configuration when implementation needs access.

No Firebase project or paid plan is needed to play. Verifier hosting is a later concrete setup step. iOS enrollment can follow Android evidence and the decision to launch there.

## Order of work

Verify Play Console → app entry/testing track → one-time product → AdMob → real verifier backend → native ad/purchase tests → signed release validation → required testing and store review.

The user asked to complete account setup before the next gameplay milestone. This guide records decisions and verified instructions; it has not purchased a domain or created an account or product.
