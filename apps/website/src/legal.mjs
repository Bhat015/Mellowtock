export const effectiveDate = '10 December 2026';

const contact = '<a href="mailto:ganeshbhat051@gmail.com">ganeshbhat051@gmail.com</a>';

export const privacySections = [
  {
    id: 'scope',
    title: 'Who we are and what this covers',
    paragraphs: [
      'Mellowtock Games is the publishing name of an individual based in India. This policy explains how information is handled through our studio website and the current Pocket Mayhem development preview.',
      `For privacy questions or requests, contact ${contact}. The preview is still in development. Advertising and in-app purchases are disabled in the ordinary preview build; this policy does not describe a live commercial game service.`,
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
    title: 'Information in the game preview',
    paragraphs: [
      'Pocket Mayhem stores gameplay progress, puzzle arrangements and preferences locally on your device or, for a browser preview, in browser storage. There is no Mellowtock player account, cloud-save service or gameplay backend in the current preview. We do not receive your saved puzzles or progress through such a service.',
      'Native builds include third-party advertising and store-billing libraries, even though advertising and purchasing features are disabled in the ordinary preview. The presence of those libraries is not a guarantee that every SDK or operating-system component performs no data processing. The final native SDK behavior and associated disclosures still require verification before a commercial release.',
      'The current Android build disables automatic app backup. Your operating system, browser and app distribution service may still handle information through their own diagnostic, backup or other features under their settings and policies; this statement does not control those independent services.',
    ],
  },
  {
    id: 'providers',
    title: 'Providers and other disclosures',
    paragraphs: [
      'We use Google services for website hosting and support email. These providers process information to deliver and protect their services. Their infrastructure may process information outside India. See the <a href="https://policies.google.com/privacy">Google Privacy Policy</a> as well as the Firebase information linked above.',
      'We do not sell personal information or use it for targeted advertising in the current website and preview. We may disclose information where needed to comply with a legal obligation, respond to a lawful request or protect people and services from abuse, using only information relevant to that purpose.',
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
      'There is no website or player account to delete in the current preview. We cannot remotely recover or erase local-only game progress. If we cannot fulfill part of a request, we will explain the reason, including any applicable legal retention requirement.',
    ],
  },
  {
    id: 'children',
    title: 'Children and family use',
    paragraphs: [
      'The website does not ask for an age, child profile or other account information. Parents and guardians should supervise support messages and avoid including unnecessary information about a child. If you believe a child has sent us personal information that should be removed, contact us so we can review and address it.',
      'Pocket Mayhem is being prepared for an audience that includes children and families. In builds with advertising enabled for testing, a neutral age-range choice is kept only on the device. We do not ask for a birthday or send the selected age range to our servers. Missing or skipped choices keep advertising requests disabled. The choice can be changed in the game settings or removed by clearing app data.',
      'Every selected age range uses the same child-directed advertising treatment and a G maximum ad content rating. Selecting an older range does not enable personalized advertising. Android builds remove advertising-ID and AdServices permissions. These safeguards do not mean that an advertising provider processes no other information; live advertising remains disabled pending release checks and complete provider disclosures.',
      'Purchases and support contact are intended for a parent or guardian. A local grown-up check adds friction before those actions; it does not establish a person’s identity or replace store payment authentication or legally required parental consent. The privacy notice remains accessible without that check. Exact store age-group declarations and commercial acceptance are still pending.',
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
      'These terms apply to the Mellowtock Games website and development previews we make available. Mellowtock Games is the publishing name of an individual based in India. References to “we” and “us” mean that publisher, not an incorporated company.',
      `Please use the website and previews in accordance with these terms and applicable law. For questions, contact ${contact}. Our <a href="/privacy">Privacy Policy</a> explains information handling. A store release or separately licensed product may have additional terms, which will be identified when applicable.`,
    ],
  },
  {
    id: 'development-preview',
    title: 'Pocket Mayhem is a development preview',
    paragraphs: [
      'The current preview contains 144 campaign puzzles across six worlds and a separate rotating collection of 30 daily puzzles. Store release and commercial configuration remain in progress; no particular release date is promised.',
      'Preview software may contain bugs, change in appearance or behavior, and work differently across devices. We may revise or discontinue a preview as development progresses. Screenshots and footage show the build identified alongside them; they do not guarantee identical behavior on every device.',
    ],
  },
  {
    id: 'content-permission',
    title: 'Using the site and our content',
    paragraphs: [
      'You may view the website and use previews made available by us for their intended personal use, subject to any license supplied with the relevant build. The Mellowtock Games and Pocket Mayhem names, game artwork, site content and software remain the property of their respective owners.',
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
      'Current game progress and settings are stored locally. There is no Mellowtock account or cloud-save recovery service. Clearing storage, changing devices, reinstalling, backup settings or preview updates can affect progress. We may be unable to recover a lost local save.',
      'We aim to keep the website and previews useful, but do not promise uninterrupted availability, compatibility with every device or a bug-free preview. This does not limit any quality, support or other rights that applicable law requires us to provide.',
    ],
  },
  {
    id: 'payments-advertising',
    title: 'Purchases and advertising',
    paragraphs: [
      'The website does not accept payments, and advertising and in-app purchases are disabled in the ordinary current game preview. Do not send payment information or money to the support email to unlock content.',
      'A future commercial release may include occasional advertising and an optional one-time remove-ads purchase. These are plans, not an offer to buy a currently available product. If enabled, the product, localized price, applicable store terms, restoration process and privacy choices will be explained at that time. Mandatory cancellation, refund and consumer rights will continue to apply.',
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
      `Publisher: Mellowtock Games, an individual based in India. Contact: ${contact}.`,
    ],
  },
];
