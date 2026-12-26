; PERSONA TALK - for AutoHotkey v1.1.31 or later
; Adapted from the Bambi Dumbtalk Script by Triskelia (Unlicense)
; Toggle: Ctrl+Alt+P
#NoEnv
#SingleInstance Force
#InstallKeybdHook
#InstallMouseHook
SetBatchLines, -1

global Active := false, Locked := false, Stage := 1, Messages := 0
global Word := "", Dirty := false, Tail := "", LastKey := 0, Count := 0
global AtStart := true, AfterI := false, SaidKitty := false, HasText := false, IsCommand := false
global Cfg := {}

ReadCfg("applicationHandled", "ALL")
ReadCfg("excludedApps", "")
ReadCfg("timeoutMinutes", 5)
ReadCfg("stage2Messages", 6)
ReadCfg("stage3Messages", 12)
ReadCfg("activationPhrases", "pspsps")
ReadCfg("countWord", "meow")
ReadCfg("countNeeded", 3)
ReadCfg("safeword", "stop")
ReadCfg("lockAfterManualOff", "true")
ReadCfg("suggestive", "true")
ReadCfg("sendDelay", 0)
ReadCfg("persona", "catgirl")
ReadCfg("gradual", "true")
ReadCfg("slips", "true")
ReadCfg("stutter", "true")
ReadCfg("saveProgress", "true")
ReadCfg("fightBack", "true")
ReadCfg("fightBackStage", 3)
ReadCfg("resetWord", "resetme")
ReadCfg("moodSwings", "true")
ReadCfg("events", "true")
ReadCfg("meter", "true")
ReadCfg("recoverWord", "wakeup")
ReadCfg("upWords", "cute,pretty,good girl,pet,kiss")
ReadCfg("downWords", "busy,later,work,boring,bye")

; Filled in by LoadPersona from the personas folder
global P := {}, Theme := {}, Slang := {}, Flirty := {}, Phrases := {}, Rules := {}
global First := {}, Later := {}, Actions := []
global Announce := false, Effected := false
global Mood := 0, Recovering := false, EventName := "", EventEnd := "", EventLine := "", EventLeft := 0
global History := [], Delim := " "
; Stage 2: third person. First mention / later mentions in the same sentence
global Boy := MakeMap("i=he|me=him|my=his|mine=his|myself=himself|i'm=he's|im=he's|i've=he's|i'll=he'll|i'd=he'd")
global Verbs := MakeMap("am=is|have=has|do=does|don't=doesn't|go=goes|try=tries|wish=wishes|miss=misses|watch=watches|think=thinks|want=wants|like=likes|love=loves|need=needs|know=knows|feel=feels|see=sees|get=gets|make=makes|say=says|mean=means|hope=hopes|guess=guesses|play=plays|look=looks|take=takes|give=gives|find=finds|come=comes|work=works|enjoy=enjoys|believe=believes")
; read the switch words once, not on every keystroke
global Switches := {}
Loop, Files, %A_ScriptDir%\personas\*, D
    Switches[A_LoopFileName] := PersonaValue(A_LoopFileName, "switchWord")
LoadPersona(Cfg.persona)

BuildMeter()
BuildMenu()

global Ih := InputHook("V I1 L0")
Ih.OnChar := Func("OnChar")
Ih.OnKeyDown := Func("OnKey")
Ih.KeyOpt("{Backspace}{Delete}{Left}{Right}{Up}{Down}{Home}{End}{PgUp}{PgDn}{Escape}", "N")
Ih.Start()
SetTimer, CheckIdle, 1000
ShowState()
return

#If Active && Allowed()
$Enter::
$NumpadEnter::
    PressEnter()
return
#If

^!m::
    Menu, Tray, Show
return

^!p::
    if (Active)
        TurnOff(true)
    else
        TurnOn()
return

~LButton::
~RButton::
    Word := "", Dirty := false, AfterI := false
    History := []
return

CheckIdle:
    if (Active && A_TickCount - LastKey > Cfg.timeoutMinutes * 60000)
        TurnOff(false)
return

ReadCfg(key, fallback) {
    IniRead, value, %A_ScriptDir%\settings.ini, SETTINGS, %key%, %fallback%
    Cfg[key] := value
}

LoadWords(section) {
    map := {}
    file := A_ScriptDir "\personas\" P.folder "\words.ini"
    IniRead, text, %file%, %section%
    Loop, Parse, text, `n, `r
    {
        pos := InStr(A_LoopField, "=")
        if (pos > 1)
            map[Trim(SubStr(A_LoopField, 1, pos - 1))] := Trim(SubStr(A_LoopField, pos + 1))
    }
    return map
}

PersonaValue(folder, key) {
    file := A_ScriptDir "\personas\" folder "\persona.ini"
    IniRead, value, %file%, Persona, %key%, %A_Space%
    return value
}

LoadPersona(folder) {
    if !FileExist(A_ScriptDir "\personas\" folder "\persona.ini") {
        MsgBox, Persona folder "%folder%" is missing.
        ExitApp
    }
    P := {folder: folder}
    for i, key in ["name", "noun", "switchWord", "stage3Word", "transition2", "transition3", "periodTails", "comeback", "event1", "event2", "recoverMid", "recoverEnd", "face"]
        P[key] := PersonaValue(folder, key)
    Theme := LoadWords("Theme"), Slang := LoadWords("Slang"), Flirty := LoadWords("Flirty")
    Phrases := LoadWords("Phrases"), Rules := LoadWords("Rules")
    n := P.noun
    First := MakeMap("i=" n "|me=" n "|my=" n "'s|mine=" n "'s|myself=herself|i'm=" n " is|im=" n " is|i've=" n " has|i'll=" n " will|i'd=" n " would")
    Later := MakeMap("i=she|me=her|my=her|mine=hers|myself=herself|i'm=she's|im=she's|i've=she's|i'll=she'll|i'd=she'd")
    Actions := []
    file := A_ScriptDir "\personas\" folder "\persona.ini"
    IniRead, text, %file%, Actions
    Loop, Parse, text, `n, `r
        Actions.Push(SubStr(A_LoopField, InStr(A_LoopField, "=") + 1))
}

; Typing a persona's switch word loads it and starts again at stage 1
CheckSwitch() {
    for folder, switchWord in Switches {
        if EndsWith(switchWord) {
            if (!Locked) {
                LoadPersona(folder)
                TurnOn()
                Dirty := true
            }
            return true
        }
    }
    return false
}

Pick(choices) {
    list := StrSplit(choices, "/")
    Random, n, 1, % list.Length()
    return list[n]
}

MakeMap(list) {
    map := {}
    Loop, Parse, list, |
    {
        pair := StrSplit(A_LoopField, "=")
        map[pair[1]] := pair[2]
    }
    return map
}

InList(item, list) {
    Loop, Parse, list, `,, %A_Space%
        if (A_LoopField = item)
            return true
    return false
}

Allowed() {
    WinGet, exe, ProcessName, A
    if InList(exe, Cfg.excludedApps)
        return false
    return Cfg.applicationHandled = "ALL" || InList(exe, Cfg.applicationHandled)
}

TurnOn() {
    Announce := false
    Active := true, Locked := false, Count := 0, Effected := false
    Mood := 0, Recovering := false, EventLeft := 0
    ; saved progress gives a head start: a quarter of past messages, short of stage 3
    Messages := Cfg.saveProgress = "true" ? Min(SavedCount() // 4, Cfg.stage3Messages - 1) : 0
    Stage := Messages >= Cfg.stage2Messages ? 2 : 1
    Word := "", Tail := "", AfterI := false, SaidKitty := false, HasText := false
    History := []
    IsCommand := false, Dirty := false, AtStart := true, LastKey := A_TickCount
    ShowState()
}

TurnOff(manual) {
    Active := false, Count := 0, Word := "", Tail := ""
    Recovering := false, EventLeft := 0, Announce := false
    if (manual && Cfg.lockAfterManualOff = "true")
        Locked := true
    ShowState()
}

ShowState() {
    state := P.name ": " (Active ? "ON - stage " Stage : "OFF")
    Menu, Tray, Tip, Persona Talk v7: %state%
    Menu, Tray, Icon, shell32.dll, % Active ? 44 : 28
    TrayTip, Persona Talk, %state%, 2
    SoundBeep, % Active ? 900 : 400, 120
    UpdateMeter()
}

OnKey(ih, vk, sc) {
    if !Allowed()
        return
    LastKey := A_TickCount
    if (vk = 8 && !GetKeyState("Ctrl")) {
        Word := SubStr(Word, 1, -1), Tail := SubStr(Tail, 1, -1)
        History := []
    } else {
        Word := "", Tail := "", Dirty := false, AfterI := false
        History := []
    }
}

OnChar(ih, char) {
    if !Allowed() {
        Word := "", Tail := ""
        History := []
        return
    }
    code := Asc(char)
    if (code = 8)
        return
    LastKey := A_TickCount
    if (code < 32) {
        Word := "", Tail := "", Dirty := false
        History := []
        return
    }
    Tail := SubStr(Tail . char, -59)
    if CheckTriggers(char)
        return
    if CheckSwitch()
        return
    ; code word: straight to stage 3 (turns the script on too, unless locked)
    if (EndsWith(P.stage3Word) && !Locked && !(Active && Stage = 3)) {
        if (!Active)
            TurnOn()
        Stage := 3, Messages := Cfg.stage3Messages, Announce := true, Recovering := false
        Tail := ""
        ShowState()
    }
    ; recovery arc: slide back one step per message
    if (Active && !Recovering && EndsWith(Cfg.recoverWord)) {
        Recovering := true, EventLeft := 0, Announce := false
        Messages := Min(Messages, Cfg.stage3Messages)
        Dirty := true, HasText := true
        UpdateMeter()
        return
    }
    if (Active && EndsWith(Cfg.resetWord)) {
        IniWrite, 0, %A_ScriptDir%\state.ini, Progress, % P.folder
        TurnOn()
        Dirty := true
        return
    }
    if (!HasText && char = "/")
        IsCommand := true
    HasText := true
    if (char ~= "^[A-Za-z']$") {
        Word .= char
        return
    }
    if (char ~= "^[ ,.!?]$") {
        if (Active && !Dirty && !IsCommand)
            Finish(char)
        if (Word != "" || Dirty)
            AtStart := false
        Word := "", Dirty := false
        if (char ~= "[.!?]")
            SaidKitty := false, AfterI := false, AtStart := true
        return
    }
    ; digits and symbols: leave this token alone (links, emoji codes)
    Word := "", Dirty := true
    History := []
}

CheckTriggers(char) {
    if (Active) {
        if EndsWith(Cfg.safeword) {
            TurnOff(true)
            return true
        }
        return false
    }
    if (Locked)
        return false
    phrases := Cfg.activationPhrases
    Loop, Parse, phrases, `,, %A_Space%
        if EndsWith(A_LoopField) {
            TurnOn()
            return true
        }
    if (char ~= "^[ ,.!?]$" && Word = Cfg.countWord && ++Count >= Cfg.countNeeded) {
        TurnOn()
        return true
    }
    return false
}

EndsWith(phrase) {
    return phrase != "" && SubStr(Tail, 1 - StrLen(phrase)) = phrase
}

; Returns the new form of the current word
Change(w) {
    if (Stage >= 2) {
        if (First.HasKey(w)) {
            isFirst := !SaidKitty
            out := SaidKitty ? Later[w] : First[w]
            ; he becomes she at stage 3
            if (Stage = 2 && (SaidKitty || w = "myself") && Boy.HasKey(w))
                out := Boy[w]
            ; the old self slips out at stage 2
            if (Cfg.slips = "true" && Stage = 2 && isFirst && w = "i" && !Effected && Chance(15))
                out := "I~ er, " out, Effected := true
            SaidKitty := true
            AfterI := (w = "i")
            return out
        }
        if (AfterI) {
            if w in really,just,totally,also,so,still,actually
                return w
            AfterI := false
            if (Verbs.HasKey(w))
                return Verbs[w]
        }
    }
    if !Fits(w)
        return w
    ; gradual takeover: early on only some words change
    if (Cfg.gradual = "true" && Stage < 3 && !Chance(30 + 70 * Messages // Cfg.stage3Messages))
        return w
    if (Stage >= 2 && Cfg.suggestive = "true" && Flirty.HasKey(w))
        return Stutter(Pick(Flirty[w]))
    if (Theme.HasKey(w))
        return Pick(Theme[w])
    if (Stage >= 2 && Slang.HasKey(w))
        return Pick(Slang[w])
    return w
}

Chance(percent) {
    Random, roll, 1, 100
    return roll <= percent
}

; A rare excited stutter, at most one slip or stutter per message
Stutter(text) {
    if (Cfg.stutter != "true" || Effected || !(text ~= "^[A-Za-z]") || !Chance(12))
        return text
    Effected := true
    return SubStr(text, 1, 1) "-" text
}

SavedCount() {
    IniRead, value, %A_ScriptDir%\state.ini, Progress, % P.folder, 0
    return value
}

; "I am a man" and similar get corrected, and push the change along
FightBack() {
    if (Cfg.fightBack != "true" || Recovering || Stage < Cfg.fightBackStage)
        return false
    typed := Delim = "`n" ? Tail : SubStr(Tail, 1, -1)
    if !(typed ~= "i)\b(i am|i'm|im)( still| totally| really)?( a)? (man|boy|guy|male|dude)$")
        return false
    Messages += 2
    fixed := (Word = "male" ? "woman" : "girl") P.comeback
    History := []
    return {erase: StrLen(Word), text: fixed, changed: true}
}

; Words with more than one meaning only change in the right context
Fits(w) {
    prev := History.Length() ? History[History.Length()].typed : ""
    if InList(w, Rules.replyOnly)
        return AtStart && Delim != " "
    if InList(w, Rules.verbOnly)
        return InList(prev, Rules.verbAfter)
    if InList(w, Rules.bodyOnly)
        return InList(prev, Rules.bodyAfter)
    return true
}

; Works out what to erase and type for the word just finished (or a phrase ending in it)
Resolve() {
    back := FightBack()
    if IsObject(back)
        return back
    if (Stage >= 2) {
        count := 3
        while (count >= 1) {
            start := History.Length() - count + 1
            if (start >= 1) {
                typed := "", shown := "", conjugated := false
                Loop, %count% {
                    item := History[start + A_Index - 1]
                    typed .= item.typed " ", shown .= item.shown " "
                    if (Verbs.HasKey(item.typed) && Verbs[item.typed] = item.shown)
                        conjugated := true
                }
                typed .= Word, shown .= Word
                if (!conjugated && Phrases.HasKey(typed)) {
                    History := []
                    return {erase: StrLen(shown), text: Capital(typed, Pick(Phrases[typed])), changed: true}
                }
            }
            count--
        }
    }
    fixed := Capital(Word, Change(Word))
    History.Push({typed: Word, shown: fixed})
    if (History.Length() > 3)
        History.RemoveAt(1)
    return {erase: StrLen(Word), text: fixed, changed: !(fixed == Word)}
}

; Capitalise at the start of a sentence, or if you typed a capital (not just "I")
Capital(typed, out) {
    if (out == typed)
        return out
    if (AtStart || (typed ~= "^[A-Z]" && !(typed ~= "^I($|')")))
        return Format("{:U}", SubStr(out, 1, 1)) . SubStr(out, 2)
    return out
}

Finish(ending) {
    Delim := ending
    r0 := Word = "" ? {erase: 0, text: "", changed: false} : Resolve()
    end := ending
    if (Stage >= 3 && ending = ".") {
        Random, r, 1, 4
        tails := StrSplit(P.periodTails, "|")
        if (r <= tails.Length())
            end := tails[r]
    }
    if (EventLeft > 0 && ending = ".")
        end := EventEnd
    if (ending != " " || Word != "")
        ReadMood(ending)
    if (Word = "")
        History := []
    if (r0.changed || end != ending)
        Emit("{BS " r0.erase + 1 "}{Text}" r0.text . end)
    if (ending != " ")
        History := []
}

PressEnter() {
    LastKey := A_TickCount
    if (!IsCommand && !Dirty && Word != "") {
        Delim := "`n"
        r0 := Resolve()
        if (r0.changed)
            Emit("{BS " r0.erase "}{Text}" r0.text)
        ReadMood("`n")
    }
    real := HasText && !IsCommand
    nextStage := Stage, extra := "", finished := false
    if (real && Recovering) {
        Messages := Max(0, Messages - 3)
        nextStage := Messages >= Cfg.stage3Messages ? 3 : Messages >= Cfg.stage2Messages ? 2 : 1
        if (Messages = 0)
            extra := P.recoverEnd, finished := true
        else if (nextStage < Stage)
            extra := P.recoverMid
    } else if (real) {
        Messages += 1
        if (Cfg.saveProgress = "true") {
            total := SavedCount() + 1
            IniWrite, %total%, %A_ScriptDir%\state.ini, Progress, % P.folder
        }
        nextStage := Max(Stage, Messages >= Cfg.stage3Messages ? 3 : Messages >= Cfg.stage2Messages ? 2 : 1)
        if (nextStage > Stage || Announce) {
            ; announce the change at the end of this message
            extra := (nextStage = 2 && !Announce) ? P.transition2 : P.transition3
            Announce := false
        } else {
            extra := Extra()
        }
    }
    if (extra != "")
        Emit("{Text} " extra)
    Emit("{Enter}")
    Word := "", Tail := "", Dirty := false
    History := []
    AfterI := false, SaidKitty := false, HasText := false, IsCommand := false
    AtStart := true, Effected := false
    if (finished) {
        IniWrite, 0, %A_ScriptDir%\state.ini, Progress, % P.folder
        TurnOff(false)
    } else if (nextStage != Stage) {
        Stage := nextStage
        ShowState()
    } else {
        UpdateMeter()
    }
}

; What to add to the end of an ordinary message: an event, a mood or an action
Extra() {
    if (Stage < 2)
        return ""
    if (EventLeft > 0) {
        EventLeft -= 1
        return ""
    }
    if (Cfg.events = "true" && Chance(8)) {
        parts := StrSplit(Chance(50) ? P.event1 : P.event2, "|")
        EventName := parts[1], EventLine := parts[2], EventEnd := parts[3], EventLeft := 3
        return EventLine
    }
    if (Cfg.moodSwings = "true" && Mood <= -2 && Chance(50))
        return "...hmph."
    bold := Cfg.moodSwings = "true" && Mood >= 2
    if (Actions.Length() && ((Stage >= 3 && Chance(bold ? 80 : 50)) || (bold && Chance(40)))) {
        Random, i, 1, % Actions.Length()
        return Actions[i]
    }
    return ""
}

; Words you type nudge the mood between -3 (pouty) and 3 (bold)
ReadMood(delim) {
    if (Cfg.moodSwings != "true")
        return
    before := Mood
    typed := delim = "`n" ? Tail : SubStr(Tail, 1, -1)
    for i, set in [[Cfg.upWords, 1], [Cfg.downWords, -1]] {
        words := set[1]
        Loop, Parse, words, `,, %A_Space%
            if (typed ~= "i)\b\Q" A_LoopField "\E$")
                Mood := Max(-3, Min(3, Mood + set[2]))
    }
    if (Mood != before)
        UpdateMeter()
}

; Small click-through gauge in the bottom right corner
BuildMeter() {
    global MeterText
    Gui, Meter:+AlwaysOnTop -Caption +ToolWindow +E0x20 +LastFound
    Gui, Meter:Color, 222222
    Gui, Meter:Font, s10 cFFB6D9, Consolas
    Gui, Meter:Add, Text, vMeterText w240 r4
    WinSet, Transparent, 210
}

UpdateMeter() {
    global MeterText
    if (!Active || Cfg.meter != "true") {
        Gui, Meter:Hide
        return
    }
    filled := Min(10, Messages * 10 // Cfg.stage3Messages)
    bar := ""
    Loop, 10
        bar .= A_Index <= filled ? "#" : "-"
    feeling := Mood >= 2 ? "bold" : Mood <= -2 ? "pouty" : "playful"
    note := Recovering ? "recovering..." : EventLeft > 0 ? EventName : "mood: " feeling
    GuiControl, Meter:, MeterText, % P.face "  " P.name "`nStage " Stage " [" bar "]`n" note
    SysGet, area, MonitorWorkArea
    ; measure the window first so display scaling can't push it off-screen
    Gui, Meter:+LastFound
    Gui, Meter:Show, Hide AutoSize
    DetectHiddenWindows, On
    WinGetPos,,, width, height
    x := areaRight - width - 20, y := areaBottom - height - 20
    Gui, Meter:Show, x%x% y%y% NoActivate
}

BuildMenu() {
    Menu, PersonaMenu, Add, catgirl, MenuPersona
    Menu, PersonaMenu, Delete, catgirl
    for folder in Switches
        Menu, PersonaMenu, Add, %folder%, MenuPersona
    for i, key in ["gradual", "slips", "stutter", "saveProgress", "fightBack", "moodSwings", "events", "meter"] {
        Menu, FeatureMenu, Add, %key%, MenuFeature
        if (Cfg[key] = "true")
            Menu, FeatureMenu, Check, %key%
    }
    Menu, Tray, Add
    Menu, Tray, Add, Turn on / off, MenuToggle
    Menu, Tray, Add, Persona, :PersonaMenu
    Menu, Tray, Add, Features, :FeatureMenu
    Menu, Tray, Add, Reset this persona's progress, MenuReset
    Menu, Tray, Add, Quit, MenuQuit
}

MenuToggle() {
    if (Active)
        TurnOff(true)
    else
        TurnOn()
}

MenuPersona(item) {
    LoadPersona(item)
    if (Active)
        TurnOn()
    else
        ShowState()
}

MenuFeature(item) {
    Cfg[item] := Cfg[item] = "true" ? "false" : "true"
    Menu, FeatureMenu, ToggleCheck, %item%
    UpdateMeter()
}

MenuReset() {
    IniWrite, 0, %A_ScriptDir%\state.ini, Progress, % P.folder
    if (Active)
        TurnOn()
}

MenuQuit() {
    ExitApp
}

; Typing with a small delay stops some apps (new Notepad) losing characters
Emit(keys) {
    if (Cfg.sendDelay > 0) {
        SetKeyDelay, % Cfg.sendDelay
        SendEvent % keys
    } else {
        SendInput % keys
    }
}
