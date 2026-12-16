# Naming

As of Dec 16, 2026

## Recommendation

Pick **Undersong**, shipped on the App Store as "Undersong: Private AI" because a music app already holds the bare name. Credences for the final name: Undersong 45%, Rúnwita 10%, a coined word 45%.

Undersong is the nearest unclaimed sibling of Undertone and Subtext: one real English word, under- plus a word for voice. Dictionaries gloss it as [an accompanying strain and, figuratively, an undertone](https://en.wiktionary.com/wiki/undersong). It names the model without making it a character: the model is the quieter second voice under yours.

The name stays cheap to change. Apple locks the bundle ID once [a build is uploaded to App Store Connect](https://developer.apple.com/documentation/xcode/changing-the-bundle-identifier), but users never see it. Give the bundle ID, app group, keychain group and CloudKit container a neutral codename, and the brand is a display name you can change in any release.

> **Superseded in part (D-30):** the codename is Whisper, not a neutral word, so the identifiers carry the working title. The brand is still a display name and stays open (Q14).

## What the name must do

The brief, as Alexander set it on 16 Dec 2026: one real word in the register of Undertone and Subtext, meaning private conversation with a trusted confidant. It may name the model's role. Six criteria test candidates against it, weighted for a public, learning-first app that still has to work on the App Store.

| Criterion | Weight | A 5 looks like |
| --- | --- | --- |
| Meaning fit | 30% | Most people read "private conversation" without an explanation |
| Distinctiveness | 25% | No app, product or trademark nearby in software; easy to search for |
| Say and spell | 15% | Spelled correctly after hearing it once |
| Chat-app feel | 15% | Works in a sentence or a tagline |
| Honesty | 10% | Promises discretion, not invulnerability ("Vault" fails) |
| Story | 5% | A true origin worth telling |

Two findings shaped the search. Words for the sound of privacy belong to dictation and voice-journal apps, because OpenAI's Whisper model made "whisper" the vocabulary of speech-to-text. And the field itself is claimed: of about 35 words checked over two rounds, more than 25 already name live AI-chat, messaging, journaling or privacy products.

## Shortlist

Scores are my judgement, 1 to 5, weighted as above; a blocking trademark is a veto. Quiet Word scored 4.40 in round 1 and was still rejected, so the scores screen out weak names rather than predict the one you will like.

| Name | Meaning | Distinct | Say/spell | Chat feel | Honest | Story | Weighted | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Undersong | 4 | 3 | 5 | 4 | 5 | 4 | 4.00 | [An accompanying strain; figuratively, an undertone](https://en.wiktionary.com/wiki/undersong), in print since [Coleridge in 1795](https://wehd.com/98/Undersong.html). Names the model as the second voice under yours, not a character. Risk: "song" reads as music. The bare name belongs to [a music AUv3 effect](https://apps.apple.com/in/app/undersong/id6802013758); GitHub has a [sleep-sound app](https://github.com/sss666518-cloud/undersong) and a [game](https://github.com/PeacockIllustrated/undersong). Nothing in AI, chat or privacy |
| Rúnwita | 2 | 5 | 2 | 2 | 3 | 5 | 3.00 | Old English for [a privy councillor, one acquainted with a person's secrets](https://bosworthtoller.com/26049); in *Beowulf*, Hrothgar mourns Æschere as his rúnwita. Its root *rún* meant [a whisper, a confidence, counsel and a secret](https://bosworthtoller.com/search?q=run), so whisper and confidant were one word. Almost nobody knows it, it needs an accent, and it casts the model as an adviser. Collisions not checked |

## Confidant framing

Naming the model as a confidant pulls against the charter's no-companion non-goal, and toward a regulated category. California's SB 243 has been in force since 1 January 2026. It covers chatbots that give humanlike responses and can meet a user's social needs, including by sustaining a relationship across interactions ([Davis Polk](https://dailyjournal.com/articles/389118-sb-243-new-safety-rules-for-ai-companion-chatbots)).

Covered operators owe crisis protocols and disclosures now, annual reporting from July 2027, and face a private right of action ([Bass Berry](https://www.bassberry.com/news/california-companion-chatbot-bill/)). Coverage turns on what the app does, not its name, but a confidant name and pitch are evidence of meeting social needs. Annual reporting also implies counting events, which a no-telemetry app cannot do without new machinery (my inference, not legal advice).

So the name describes the conversation or the model's quiet role, never a friend.

## Ruled out

Each name below was either rejected on taste or is already used by a live product in AI chat, messaging, journaling or privacy.

| Name | Why it is out | Evidence |
| --- | --- | --- |
| Quiet Word, Cogar, Whisht | Round-1 shortlist, rejected on taste | Alexander, 16 Dec 2026 |
| Subtext | Already in use | Alexander, 16 Dec 2026 |
| Whisper, Wispr, Whispra | Whisper is OpenAI's speech model and the default name in on-device speech; Wispr Flow is a popular AI dictation app; Whispra is a voice journal | [WhisperKit](https://github.com/argmaxinc/WhisperKit), [Wispr Flow](https://apps.apple.com/app/id6497229487), [Whispra](https://apps.apple.com/us/app/-/id6746568356) |
| Aside | Aside Chat is a private, on-device AI chat app: the same concept | [App Store](https://apps.apple.com/app/id6771574702) |
| Confer | Moxie Marlinspike's private AI chat | [App Store](https://apps.apple.com/app/id6760171224) |
| Confidant, Confide, Confessional | AI companion and confession apps fill the field, several of them private and on-device | [AI Confidant](https://apps.apple.com/us/app/id6455427454), [Confide AI](https://apps.apple.com/app/confide-ai/id6739830080), [Hushli](https://apps.apple.com/us/app/-/id6748250163), [Confessional](https://apps.apple.com/us/app/id6757867996) |
| Counsel, Council | A medical AI service and a private AI journal | [Counsel Health](https://apps.apple.com/us/app/counsel-health/id6478027487), [Council](https://apps.apple.com/app/id6781214823) |
| Discretion | An on-device privacy photo app; "discreet" is affair-dating vocabulary | [Discretion](https://apps.apple.com/us/app/discretion/id1635616662), [Ashley Madison](https://apps.apple.com/us/app/ashley-madison-discreet-dating/id359478823) |
| Secretum | Petrarch's private dialogue with Augustine, but also a Solana encrypted messenger and a 2012 secrets app | [CB Insights](https://www.cbinsights.com/company/secretum), [TI Inside](https://www.tiinside.com.br/en/16/04/2012/Brazilian-security-app-gets-iPad-version/) |
| Tacenda, Tacit | Tacendum is an encrypted iOS messenger; Tacit is an iOS AAC app built on Foundation Models | [Tacendum](https://marlvel.ai/apps/tacendum-private-messaging), [Tacit](https://hackernoon.com/inside-tacit-an-aac-app-built-around-a-two-tap-rule) |
| Subvocal | Y Combinator-backed silent-speech glasses for prompting AI | [The Register](https://www.theregister.com/a/5307070) |
| Colloquy | An open-source chat client since 2008, and an Obsidian plugin for AI conversations | [App Store](https://apps.apple.com/us/app/colloquy/id302000478), [Obsidian](https://community.obsidian.md/plugins/colloquy) |
| Soliloquy, Duologue | Soliloquy Apps makes an AI voice journal; Dualogue is an AI-twin journal | [Audio Diary](https://apps.apple.com/app/id6444500487), [Dualogue](https://apps.apple.com/us/app/-/id6760669261) |
| Unheard, Innermost | An AI voice journal and a journaling app; Innerly and others crowd the prefix | [UnHeard](https://apps.apple.com/qa/app/my-daily-diary-unheard/id6757721805), [Innermost](https://chrome-stats.com/d/id6761146483), [Innerly](https://apps.apple.com/app/id6474980636) |
| Candour | Feedback and anonymous-messaging apps | [Candor](https://apps.apple.com/us/app/candor-only-truths-no-lies/id1661979776), [Candour](https://apps.apple.com/us/app/-/id6472616973) |
| Egeria | Numa's night-time counsellor, but an open-metadata project shares the name, Egerie sells cyber-risk software, and it casts the model as a female adviser | [Egeria myth](<https://www.wikiwand.com/en/Egeria_(mythology)>), [Egeria project](https://alternativeto.net/browse/all/?tag=odpi), [Egerie](https://cybersectools.com/companies/egerie) |
| Murmur | At least five apps, including on-device dictation and anonymous chat | [Murmur Keyboard](https://apps.apple.com/app/id6761157714), [Murmur: Discreet & Safe Chat](https://apps.apple.com/us/app/-/id6742549188) |
| Sotto, Sussurro, Susurrus, Viska | A private journal, a voice keyboard and on-device transcription apps; Susurrus sounds like Sussurro | [Sotto](https://www.producthunt.com/products/sotto/reviews), [Sussurro](https://apps.apple.com/us/app/sussurro-whisper-audio-to-text/id6742109110), [Viska](https://apps.apple.com/app/viska/id6757442705) |
| Snug | Snug Safety, an established daily check-in app | [App Store](https://apps.apple.com/us/app/snug-safety/id1122758716) |
| Sub Rosa | Used by an encrypted messenger and a defence-department secure browser | [Subrosa](https://www.producthunt.com/products/subrosa/alternatives), [Sub Rosa browser](https://iphoneaddict.fr/apps/productivite/sub-rosa.html) |
| Undertone | A private therapy-notes app | [App Store](https://apps.apple.com/app/id6762648260) |
| Understory, Undernote | A Mac notes app and an Android app | [Understory](https://alternativeto.net/software/understory-zettelkasten-notes/about/), [Undernote](https://play.google.com/store/apps/developer?id=GAPdev) |
| Alcove | Mind Alcove and Our Alcove, both AI mental-health apps | [Mind Alcove](https://apps.apple.com/us/app/id1549845703) |
| Tacet | A cognitive-fitness app, a metronome and a puzzle game | [Product Hunt](https://www.producthunt.com/products/tacet) |

## Before committing

None of these could be checked from here; they decide whether the pick survives.

- [ ] Trademark search for Undersong in classes 9 and 42: EUIPO TMview, USPTO, and Ireland's IPOI
- [ ] Reserve "Undersong: Private AI" or similar in App Store Connect, which rejects names already in use
- [ ] Check the .app and .com domains, plus GitHub and social handles
- [ ] Say it aloud to five people; ask them to spell it and guess what the app does, and count how many say music
- [ ] Check meanings in the main App Store languages
- [ ] Pick a neutral codename for the bundle ID, app group, keychain group and CloudKit container; only the display name carries the brand
- [ ] Log the decision as D-20, then set the repo name, display name and Swift package names
