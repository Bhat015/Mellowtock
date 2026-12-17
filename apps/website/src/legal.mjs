export const effectiveDate = '17 December 2026';

const contact = '<a href="mailto:ganeshbhat051@gmail.com">ganeshbhat051@gmail.com</a>';

export const privacySections = [
  {
    id: 'scope',
    title: 'Who we are and what this covers',
    paragraphs: [
      'MellowtockGames is the publishing name of an individual based in India. This policy covers our website, Pocket Mayhem and Tidy Tuck. Pocket Mayhem version 1.0.0 (build 5) on Google Play and the Tidy Tuck ad-free builds keep gameplay data on your device.',
      `If your Pocket Mayhem build offers ads or Remove Ads, see <a href="#mobile-ads">Advertising and privacy choices</a> and <a href="#purchase-verification">Google Play purchase verification</a>. For privacy questions or requests, contact ${contact}.`,
    ],
  },
  {
    id: 'website',
    title: 'When you visit the website',
    paragraphs: [
      'The site has no user accounts, contact forms or newsletter signup. We do not add analytics, advertising trackers or cookie-based profiling to the site.',
      'Google Firebase Hosting delivers the website. Hosting necessarily involves processing connection and request information. Google states that Firebase Hosting uses incoming IP addresses to detect abuse and provide usage analysis, and retains IP data for a few months. This provider processing is separate from adding an analytics tracker to the website.',
      'Read the <a href="https://firebase.google.com/support/privacy">Firebase privacy and security information</a> for details about hosting, its infrastructure and provider retention practices.',
    ],
  },
  {
    id: 'support',
    title: 'When you contact us',
    paragraphs: [
      'If you email us, we receive your email address, any name your email service supplies, your message and any attachments you choose to send. We use that information to reply, investigate the issue you report and keep an appropriate record of the conversation. We do not add you to a marketing list.',
      'Support correspondence is handled through Gmail. Please send only information needed to explain the issue. Do not send passwords, payment-card details or identity documents.',
    ],
  },
  {
    id: 'game-preview',
    title: 'Information in the ad-free games',
    paragraphs: [
      'The ad-free games do not collect or share personal data off your device through the app. Gameplay progress, puzzle and box arrangements, earned cosmetics and stars, hints and preferences stay in local storage. Tidy Tuck’s daily box is generated on your device. Game artwork, fonts and audio are bundled with each app. There is no MellowtockGames player account, cloud-save service, active gameplay backend, analytics or crash-reporting service. We do not receive your progress or gameplay activity.',
      'Each native app includes advertising and store-billing libraries, but their advertising, consent and purchasing features are inactive in these ad-free versions. They do not initialize advertising or consent services, connect to billing or a purchase-verification service, or send personal data to those services. Including these libraries does not mean that their online features are enabled.',
      'If you choose a support or website link, a game opens your external email app or browser without attaching player data. Information you then send by email, or connection data processed when you visit the website, is covered by the separate website and support sections above. A separately provided browser preview keeps its game saves in browser storage; loading it also involves its hosting provider.',
      'The current Android builds disable automatic app backup. Your operating system, browser and app distribution service may still handle information through their own diagnostic, backup or other features under their settings and policies; this statement does not control those independent services.',
    ],
  },
  {
    id: 'mobile-ads',
    title: 'Advertising and privacy choices in Pocket Mayhem',
    paragraphs: [
      'In the ad-supported Android build, an interstitial ad can appear between campaign puzzles. You can skip the age question and play without ads. If you choose a range, the game saves it on this device. Google’s User Messaging Platform receives a signal indicating whether the player is under 18 and uses regional settings to determine which privacy choices to show. We do not ask for a birthday or send your selected age range to the studio.',
      'Every ad request uses child-directed treatment and a G maximum ad content rating. In Settings you can change or clear your age choice and open Privacy choices when Google makes them available. The app requests no Android advertising-ID or AdServices permissions.',
      'When advertising is active, Google Mobile Ads can collect and share IP addresses (which can indicate approximate location), app interactions, diagnostic data and device or account identifiers. Google uses these for advertising, analytics and fraud prevention. Google describes its SDK data practices in its <a href="https://developers.google.com/admob/android/privacy/play-data-disclosure">mobile ads disclosure</a> and its <a href="https://policies.google.com/privacy">Privacy Policy</a>. Puzzle solutions and saved progress stay on the device.',
    ],
  },
  {
    id: 'purchase-verification',
    title: 'Google Play purchase verification in Pocket Mayhem',
    paragraphs: [
      'Google Play handles checkout. When Pocket Mayhem checks or restores a purchase, including after reopening the game, it sends the product ID, Play purchase token and, when supplied by Play, the purchase ID to our verifier over HTTPS. The game keeps purchase evidence on the device so an interrupted verification can finish. Card and bank details stay with the payment provider.',
      'Our verifier uses Google Play to check ownership, acknowledge the purchase and process refunds or revocations. We store the token, status and timestamps in restricted Google Cloud Firestore records while we need them to restore or recheck an active purchase. We do not save the optional purchase ID in that database. The service does not receive puzzle progress, birthdays or a child profile.',
      'When we reject a purchase or confirm revocation, we clear the raw token and schedule the remaining record for deletion after 90 days. Unresolved records that have never granted ownership are scheduled to expire after 30 days. To limit repeated requests, we keep counters based on a daily keyed hash of the connection IP address and a token fingerprint for up to one day before scheduled deletion. Database cleanup runs asynchronously.',
      `Google Cloud and Firebase also process network request information to operate and protect the service. A parent, guardian or tester may contact ${contact} about a billing privacy request. Please do not send a purchase token, password or payment details by email.`,
    ],
  },
  {
    id: 'providers',
    title: 'Providers and other disclosures',
    paragraphs: [
      'We use Google for website hosting, support email, mobile ads, privacy choices, checkout and purchase verification where those features are enabled. These services may process information outside India. See the <a href="https://policies.google.com/privacy">Google Privacy Policy</a> and the Firebase information above.',
      'We do not sell personal information or use it for targeted advertising in the website or ad-free games. We may disclose information we hold, such as support correspondence, where needed to comply with a legal obligation, respond to a lawful request or protect people and services from abuse, using only information relevant to that purpose.',
      'External links, including links to source code, app stores or other services, take you to services with their own privacy practices. This policy does not replace those notices.',
    ],
  },
  {
    id: 'retention-security',
    title: 'Retention and security',
    paragraphs: [
      'We keep support correspondence for as long as it is reasonably needed to resolve the request, handle related follow-up and meet applicable recordkeeping or legal requirements. Provider-managed request data follows the provider practices described above. We do not promise an exact deletion date for copies in provider backups or records we must legally retain.',
      'The website uses HTTPS. We use reasonable access and account safeguards for information we handle, but no website, device or email system can be guaranteed completely secure. Please contact us if you believe information has been exposed or misused.',
    ],
  },
  {
    id: 'choices-rights',
    title: 'Your choices and privacy requests',
    paragraphs: [
      'You can clear local game data through your device or browser settings. Clearing app data or removing the app may remove progress from that installation; device backups, restored copies or another browser profile may retain a separate copy. Check your device and backup settings if you also want those copies removed.',
      `Email ${contact} to ask about information we hold, request access, correction or deletion, or raise a privacy concern. Depending on the law that applies to you, you may have additional rights to restrict or object to processing, receive a copy of information, or complain to a relevant authority. We will handle requests as applicable law requires and may need limited information to verify the request.`,
      'There is no website or player account to delete in the ad-free games. We cannot remotely recover or erase local-only game progress. If we cannot fulfill part of a request, we will explain the reason, including any applicable legal retention requirement.',
    ],
  },
  {
    id: 'children',
    title: 'Children and family use',
    paragraphs: [
      'The website does not ask for an age, child profile or other account information. Parents and guardians should supervise support messages and avoid including unnecessary information about a child. If you believe a child has sent us personal information that should be removed, contact us so we can review and address it.',
      'Pocket Mayhem is for players ages 6 and up, including children and families. Version 1.0.0 on Google Play works without an age choice, advertising or in-app purchases.',
      'Tidy Tuck is being prepared for players of all ages, including children and families. Its ad-free candidate and planned first public release do not ask players for an age or birthday and do not collect or share children’s personal data off the device through the game. Any later update with advertising will require appropriate age screening, child-directed advertising safeguards and accurate provider disclosures before it is made available.',
      'In Pocket Mayhem builds with ads, players can skip the age choice and keep playing. The advertising settings and information sent to Google are described under <a href="#mobile-ads">Advertising and privacy choices</a>.',
      'Parents and guardians should handle support contact for children. A grown-up check guards purchases and certain external actions. You can open this privacy notice without an account or age check.',
    ],
  },
  {
    id: 'privacy-updates',
    title: 'Changes to this policy',
    paragraphs: [
      'We will update this policy as the website and game develop. Before enabling production advertising, payments, analytics, accounts or other online features, we will review the actual data flows and provide the relevant disclosures and choices. We will obtain consent where required.',
      'The effective date identifies this version. Where a change materially affects how we handle personal information, we will provide an appropriate notice rather than relying solely on an unannounced edit.',
    ],
  },
];

export const termsSections = [
  {
    id: 'about-terms',
    title: 'About these terms',
    paragraphs: [
      'These terms apply to the MellowtockGames website, Pocket Mayhem and Tidy Tuck, including the Pocket Mayhem Android billing test. MellowtockGames is the publishing name of an individual based in India.',
      `Please use the website and game in accordance with these terms and applicable law. For questions, contact ${contact}. Our <a href="/privacy">Privacy Policy</a> explains information handling. App-store terms or a separately supplied product license may also apply and will be identified when applicable.`,
    ],
  },
  {
    id: 'development-preview',
    title: 'Game versions and availability',
    paragraphs: [
      'Pocket Mayhem is available on Google Play. Version 1.0.0 includes 144 campaign puzzles and 30 daily puzzles, with free hints and retries. Versions that offer ads or Remove Ads are covered by the purchases and advertising section below.',
      'The current Tidy Tuck preview contains 160 boxes across eight rooms and a daily box generated on the device. Its first public release is also planned to be ad-free with no in-app purchases. It is not yet available in app stores, and no particular release date is promised.',
      'Preview software may contain bugs, change in appearance or behavior, and work differently across devices. We may revise or discontinue a preview as development progresses. Screenshots and footage show the build identified alongside them; they do not guarantee identical behavior on every device.',
    ],
  },
  {
    id: 'content-permission',
    title: 'Using the site and our content',
    paragraphs: [
      'You may view the website and use the game and previews made available by us for their intended personal use, subject to any license supplied with the relevant build. The MellowtockGames, Pocket Mayhem and Tidy Tuck names, game artwork, site content and software remain the property of their respective owners.',
      'These terms do not grant a general right to redistribute, sell or commercially reuse our code, artwork or branding. Public access to a source repository is not itself an open-source license. Any express license in a file or package, including licenses for third-party fonts and dependencies, continues to apply. Nothing here limits uses that applicable law permits without permission.',
    ],
  },
  {
    id: 'acceptable-use',
    title: 'Acceptable use',
    paragraphs: [
      'Do not use the site or previews to distribute malware, attempt unauthorized access, disrupt services, impersonate the publisher, mislead others or infringe another person’s rights. Do not bypass security controls or use the services for unlawful activity.',
      `If you find a security issue, report it to ${contact} with enough detail for us to investigate, without exposing other people’s information or causing avoidable disruption.`,
    ],
  },
  {
    id: 'progress-availability',
    title: 'Local progress and availability',
    paragraphs: [
      'Current game progress and settings are stored locally. There is no MellowtockGames account or cloud-save recovery service. Clearing storage, changing devices, reinstalling, backup settings or preview updates can affect progress. We may be unable to recover a lost local save.',
      'We aim to keep the website and previews useful, but do not promise uninterrupted availability, compatibility with every device or a bug-free preview. This does not limit any quality, support or other rights that applicable law requires us to provide.',
    ],
  },
  {
    id: 'payments-advertising',
    title: 'Purchases and advertising',
    paragraphs: [
      'The website does not accept payments. Pocket Mayhem version 1.0.0 and the ad-free Tidy Tuck builds have no in-app purchases. Google Play handles payments in Pocket Mayhem builds that offer Remove Ads.',
      'In a Pocket Mayhem Android build that offers Remove Ads, this is an optional one-time Google Play purchase that disables automatic ads. All puzzles remain free. A grown-up can review the local price in the Play checkout and restore ownership through the game using the same Google Play account. A revoked purchase no longer grants ad removal. Google Play’s purchase terms and applicable cancellation, refund and consumer rights apply.',
      'The billing test is intended for adult license testers. Check that Google Play shows a test payment method before confirming a test transaction. An ordinary payment method can incur a charge.',
    ],
  },
  {
    id: 'third-party-services',
    title: 'Third-party services and links',
    paragraphs: [
      'The site uses Firebase Hosting and may link to services such as GitHub or app stores. Your use of those services may be subject to their own terms. A link does not mean that we control the destination or endorse everything on it.',
      'Third-party software and assets are subject to their applicable licenses. These terms do not replace or remove rights granted by those licenses.',
    ],
  },
  {
    id: 'responsibility-law',
    title: 'Responsibility and applicable law',
    paragraphs: [
      'The website and preview are provided for information and entertainment. To the extent permitted by law, we do not give additional warranties beyond those expressly stated. Nothing in these terms excludes or limits liability for fraud, deliberate misconduct or any responsibility that cannot lawfully be excluded or limited.',
      'These terms are governed by the laws of India, subject to any mandatory protections that apply where you live. They do not remove your statutory consumer rights or prevent you from bringing a matter before a court or authority that is legally entitled to hear it.',
      `Please contact ${contact} if a problem arises so we have an opportunity to help. Contacting us first is not a condition that removes your legal remedies.`,
    ],
  },
  {
    id: 'terms-updates',
    title: 'Changes and contact',
    paragraphs: [
      'We may update these terms as the project develops. The effective date identifies the current version. Material changes will be explained through an appropriate notice, and any agreement or consent required by law will be obtained. An update does not retrospectively remove rights you already have.',
      `Publisher: MellowtockGames, an individual based in India. Contact: ${contact}.`,
    ],
  },
];
