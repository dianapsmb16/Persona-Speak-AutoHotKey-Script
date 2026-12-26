# Persona-Speak-AutoHotKey-Script-

DISCLAIMER: This is entirely AI generated code, take caution!

Originally inspired by https://github.com/Triskelia/Bambi-Dumbtalk-Script/releases

A lightweight AutoHotkey v1.1.32 persona-switcher for managing masculine-to-feminine text editing transformation presets—handling tray/hotkey cycling, persistent state, and folder launching to change typed words into an alternate persona.

# Persona Talk

A prototype AutoHotkey 1.1 typing/text-transformation script featuring five male-to-female personas, staged progression, mood/event modifiers, and customizable word-swap dictionaries.

> **Requirements:** AutoHotkey **1.1.31 or later** (not AutoHotkey v2).

---

## Getting Started

1. Keep the project folder intact and run `PersonaTalk.ahk`.
2. The script starts **OFF**, initialized to the persona configured in `settings.ini`.
3. Restart `PersonaTalk.ahk` after editing any `.ini` file.

---

## Controls & Lifecycle

* **Turn on:** A persona's switch word, `"pspsps"`, `"meow"` ×3, or `Ctrl+Alt+P`.
* **Turn off:** `"stop"` or `Ctrl+Alt+P` (both end everything immediately).
* **Manual lock:** After you manually turn it off, only `Ctrl+Alt+P` can turn it back on.
* **Idle timeout:** Automatically turns off after 5 minutes without typing.
* **Persona switching:** Restarts progression at Stage 1.

---

## Progression Stages

A *message* is defined as a single press of **Enter**.

* **Stage 1 (start):** Persona word swaps; `"I"` is unchanged.
* **Stage 2 (after 6 messages):** Third-person reference uses `"he"`, expanded vocabulary, and flirting swaps.
* **Stage 3 (after 12 messages):** Third-person reference uses `"she"`, random actions, and new period endings.
* **Transitions & actions:** Each stage change appends a transition line to that message. Stage 3 actions appear on roughly **1 in 2** messages.

---

## Transformation Extras

Each option below can be toggled in `settings.ini`:

* **Gradual:** Swap probability starts around ~30% and ramps up to 100%.
* **Slips:** At Stage 2, occasional slips (e.g., `"I~ er, this kitty"`).
* **Stutter:** Occasional stutters on flirty words (e.g., `"p-please"`).
* **Progress:** One-quarter of prior messages carry over as a head start (capped just below Stage 3). Use `"resetme"` to clear progress for the active persona.
* **Fighting back:** Phrases like `"I am a man"` (or `boy`, `guy`, `male`, `dude`) are corrected and advance progression by 2 messages (Stage 3 only by default; configurable via `fightBackStage` in `settings.ini`).

---

## Mood, Events, and Recovery

* **Mood:** Keywords like `"cute"` or `"pet"` push a bolder mood (more actions); words like `"busy"` or `"later"` trigger a pouty mood (e.g., `"...hmph."`).
* **Events:** Starting at Stage 2, an 8% per-message chance triggers a themed spell lasting 3 additional messages with custom period endings.
* **Recovery:** `"wakeup"` steps back toward Stage 1 across successive messages, then disables the script and clears that persona's saved progress.

---

## Meter & Tray Menu

* **On-screen gauge:** A small bottom-right meter displays the active persona, stage, and mood while enabled. **Note:** It will be visible during screen shares.
* **Menu access:** Press `Ctrl+Alt+M` or right-click the tray icon (which may be hidden under the `^` overflow arrow by the clock).
* **Tray actions:** Toggle on/off, switch personas, toggle features, reset progress, or quit. Menu overrides persist until restart.

---

## Swap Rules (All Personas)

* **Standalone replies:** Reply words (`yes`, `sure`, `thanks`, etc.) swap only when used as standalone replies.
* **Part-of-speech gating:** Verbs (`like`, `want`, `look`, etc.) swap only when functioning as verbs.
* **Escape syntax:** Prefix a word with `/` to leave it as typed; prefix a message with `/` to bypass swaps entirely.

---

## Personas

| Persona | Total Swaps | Switch Word | Jump to Stage 3 | Third Person |
| --- | --- | --- | --- | --- |
| **Catgirl** | 1000 | `"catmode"` | `"catnip"` | `"this kitty"` |
| **Succubus** | 1000 | `"hellmode"` | `"brimstone"` | `"this temptress"` |
| **Vampiress** | 1000 | `"vampmode"` | `"moonrise"` | `"this lady"` |
| **Android** | 1000 | `"botmode"` | `"firmware"` | `"this unit"` |
| **Princess** | 1000 | `"royalmode"` | `"coronation"` | `"this princess"` |

### Catgirl

* **Stage 2 transition:** `*ears start twitching atop his head* w-wait, why is this kitty talking like that...?`
* **Stage 3 transition:** `*tail swishes as her voice turns soft and sweet* mmm... she doesn't remember ever being a boy~`
* **Sample swaps:**
* *Stage 1 (428 total):* `perceive` → `purrceive`, `perceived` → `purrceived`, `perceives` → `purrceives`, `perception` → `purrception`
* *Stage 2 (475 total):* `really` → `rly`, `very` → `sooo`, `though` → `tho`, `through` → `thru`
* *Flirty (63 total):* `hi` → `hey there, cutie~`, `hello` → `hey there, cutie~`, `hey` → `heyyy~`, `yes` → `yes please~`


* **Stage 3 actions:** `*tail swish*`, `*ears perk*`, `*purrs*`, `*licks paw*`

### Succubus

* **Stage 2 transition:** `*two little horns push through his hair* W-wait, why is this temptress purring every word...?`
* **Stage 3 transition:** `*her wings unfurl as her voice drips like honey* Mmm... a man? She can't recall ever being one~`
* **Sample swaps:**
* *Stage 1 (23 total):* `hi` → `well, hello`, `hello` → `well, well, hello`, `bad` → `wicked`, `very` → `sinfully`
* *Stage 2 (952 total):* `good` → `delicious`, `great` → `divine`, `cute` → `tempting`, `pretty` → `ravishing`
* *Flirty (18 total):* `yes` → `mmm, yes~`, `sure` → `for you? Anything~`, `thanks` → `you're too sweet, darling~`, `hey` → `hey there, mortal~`


* **Stage 3 actions:** `*tail curls around your wrist*`, `*wings stretch lazily*`, `*traces a nail along your jaw*`, `*winks slowly*`

### Vampiress

* **Stage 2 transition:** `*his canines lengthen and his words slow* How curious... why does this lady speak so?`
* **Stage 3 transition:** `*her silks rustle as she rises, pale and lovely* She has been a lady for centuries. What man?~`
* **Sample swaps:**
* *Stage 1 (28 total):* `hi` → `good evening`, `hello` → `good evening`, `hey` → `ah, there you are`, `yes` → `indeed`
* *Stage 2 (948 total):* `tired` → `weary`, `happy` → `delighted`, `angry` → `vexed`, `bored` → `languid`
* *Flirty (16 total):* `thanks` → `how gallant of you~`, `cute` → `enchanting`, `pretty` → `exquisite`, `hot` → `feverish`


* **Stage 3 actions:** `*fangs glint*`, `*swirls a glass of something red*`, `*offers a gloved hand*`, `*gazes through dark lashes*`

### Android

* **Stage 2 transition:** `*a soft chime sounds in his chest* Warning: voice module reconfiguring. W-why does this unit sound like that?`
* **Stage 3 transition:** `*her new voice hums, warm and smooth* Update complete. She cannot find any record of being a man~`
* **Sample swaps:**
* *Stage 1 (65 total):* `yes` → `affirmative`, `yeah` → `affirmative`, `yep` → `affirmative`, `no` → `negative`
* *Stage 2 (896 total):* `the` → `th-the`, `because` → `b-because`, `what` → `wh-what`, `why` → `query: why`
* *Flirty (29 total):* `yes` → `affirmative, gladly~`, `sure` → `anything within my parameters~`, `fine` → `operating beautifully~`, `nice` → `mmm, pleasant input~`


* **Stage 3 actions:** `*soft whirr*`, `*optics brighten*`, `*cooling fans spin up*`, `*tilts her head, studying you*`

### Princess

* **Stage 2 transition:** `*a tiara settles on his head and will not budge* E-excuse me, why does this princess sound so fancy?`
* **Stage 3 transition:** `*her gown swishes as she pouts prettily* A prince? Silly. She has always been a princess... now pay attention to her~`
* **Sample swaps:**
* *Stage 1 (21 total):* `hi` → `you may greet me`, `hello` → `you may greet me`, `ok` → `I shall allow it`, `okay` → `I shall allow it`
* *Stage 2 (959 total):* `like` → `suppose I like`, `love` → `secretly adore`, `miss` → `noticed your absence, I mean`, `tired` → `in need of pampering`
* *Flirty (13 total):* `thanks` → `hmph... thank you, I suppose~`, `sure` → `only because you asked nicely~`, `nice` → `rather sweet, actually~`, `hug` → `royal cuddle`


* **Stage 3 actions:** `*flips her hair*`, `*adjusts her tiara*`, `*pouts*`, `*holds out her hand to be kissed*`

---

## Files & Privacy

* `settings.ini` — Shared configuration (allowed apps, timers, triggers, safeword).
* `personas\<name>\persona.ini` — Code words, stage transition lines, and actions.
* `personas\<name>\words.ini` — Word-swap dictionaries.
* `state.ini` — Stores only per-persona message counts.

**Privacy notes:**

* Typing is monitored in allowed apps even while the script is toggled off.
* Nothing typed is saved to disk or transmitted externally.
* **Browser password fields are not excluded**—disable the script before entering credentials.
