# Pocket Mayhem — Account Setup

Official guidance checked on 8 December 2026. Neither Play Console nor AdMob accounts exist yet. The preview works while setup proceeds.

## Play Console

1. Open [Play Console registration](https://play.google.com/console/signup) with the Google account that should own the app.
2. Choose **Personal** for an individual publisher or **Organization** for the actual publishing organization.
3. Complete Google's agreement, payment, identity/contact, and device checks. The listed fee is **US$25 once**. [Official signup guide](https://support.google.com/googleplay/android-developer/answer/6112435?hl=en).
4. Prepare the required legal/contact details. Organizations normally need a D-U-N-S number. Review the public profile information Google displays. [Required account information](https://support.google.com/googleplay/android-developer/answer/13628312?hl=en).

A new **personal** account currently needs **12 testers continuously opted in for 14 days** in a closed test before applying for production access. Internal testing alone does not satisfy this gate; Google then assesses the production-access application. This is an external dependency independent of coding speed. [Official testing requirements](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en).

Create the app entry when the account is ready. Confirm package identity, display name, support email, countries, and audience before the first upload. The development package is `com.pocketmayhem.pocket_mayhem`. The project will prepare the signed App Bundle, actual screenshots, descriptions, and technical declarations during release work.

## One-time Remove Ads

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

Development continues alongside these steps. This document has not created any account or product.
