# Buried · Handbuch

[Start](#schnellstart) · [Fenster](#fenster) · [Elemente](#elemente) · [Tools](#tools) · [Profile](#profile) · [Fehlersuche](#fehlersuche)

## Schnellstart

Öffne [example.luau](example.luau), um alle Elemente mit Live-Vorschau auszuprobieren. [rell_seas_base.luau](rell_seas_base.luau) enthält die Tabs und die fertige Profilverwaltung. Beide laden [UI/Library](UI/Library). Diese lädt [UI/Manager](UI/Manager) für Eingaben, Dienste, Dateien und Aufräumen.

Die Beispiele setzen eine Luau-Umgebung mit Roblox-UI, Zugriff auf CoreGui, game:HttpGet und loadstring voraus. Die Profile brauchen zusätzlich lokale Dateifunktionen. Ein normales Studio-LocalScript bietet diese Kombination nicht. Prüfe extern geladenen Code vor der Nutzung. Der Branch main kann sich ändern.

Dieses vollständige Beispiel verbindet einen Regler mit einer Anzeige. Mit der rechten Umschalttaste holst du das Fenster nach dem Ausblenden zurück.

~~~lua
local repo = "https://raw.githubusercontent.com/sodawas/Buried/refs/heads/main/UI/";
local library = loadstring(game:HttpGet(repo .. "Library"))();
local window = library:CreateWindow({
    Title = "Buried",
    Subtitle = "Winter",
    Christmas = true,
    Theme = "Default",
    StartupAnimation = true,
    Language = "de",
    Translations = { Volume = "Lautstärke" },
    Size = Vector2.new(860, 580),
    Transparency = .16,
    DeferShow = true,
});
local main = window:CreateTab({ Title = "Main" });
local left = main:CreateSection({ Title = "Audio", Side = "Left" });
local right = main:CreateSection({ Title = "Preview", Side = "Right" });
local meter = right:CreateProgress({ Text = "Volume", Default = 50 });
local volume = left:CreateSlider({
    Text = "Volume",
    Limits = { 0, 100 },
    Increment = 1,
    Default = 50,
    Flag = "audio_volume",
    Callback = function(value)
        meter:SetValue(value);
    end,
});
left:CreateKeybind({
    Text = "Toggle UI",
    Default = "RightShift",
    Callback = function() window:Visibility(); end,
});
window:Show();
~~~

## Fenster

| Option | Wirkung |
| --- | --- |
| Title, Subtitle | Titel und zweite Zeile. Mit `window:SetSubtitle("Winter")` aktualisieren. |
| Christmas | Standardmäßig aktiv. `false` entfernt Dekoration und Schneefall beim Erstellen. |
| Theme | Standard ist `"Default"`. `"Crystal"` und `"Christmas"` sind weitere Farbpaletten. Die Dekoration bleibt unabhängig davon. |
| StartupAnimation | `true` spielt das Intro vor dem Fenster ab. Example und Base aktivieren es. |
| Size | Vector2 in Pixeln. Standard 860 × 580. Die Base setzt explizit 750 × 500. Das Fenster passt sich kleinen Bildschirmen an. |
| Transparency | 0 ist deckend, 1 durchsichtig. Zur Laufzeit etwa `window:SetTransparency(.25)`. |
| Language, Translations | `"en"` oder `"de"`. Eigene Übersetzungen ordnen dem englischen Original die deutsche Anzeige zu. Unbekannte Texte bleiben erhalten. |
| DeferShow | Bei `true` zuerst Elemente anlegen und Profile laden, danach `window:Show()` aufrufen. |

### Bedienung

- Lupe oder **Strg + F** öffnet die Suche. Das kleine × im Feld leert die Eingabe. **Esc** schließt die Suche. Im Code übernimmt das `window:CloseSearch()`.
- Das Sprachsymbol wechselt die Sprache. Im Code geht das mit `window:SetLanguage("de")`.
- **−** minimiert, **+** stellt wieder her. Entsprechend funktionieren `window:Minimize(true)` und `window:Minimize(false)`.
- Das **× oben rechts** blendet das Fenster aus. `window:Visibility(true)` zeigt es wieder an. Ohne Argument wechselt die Sichtbarkeit. `window:Exit()` beendet die Instanz.
- Scrolle mit Mausrad oder Touch über der jeweiligen Spalte. Die Leisten bleiben unsichtbar.
- Mit `main.Focus()` wechselst du zum Tab. `left:Search("volume")` filtert eine Section, `left:Search("")` setzt sie zurück.

## Elemente

Die folgenden Beispiele verwenden die Variablen aus dem Schnellstart. Ergänze sie vor `window:Show()`. `Text` ist die Beschriftung, `Default` der Startwert und `Callback` die Reaktion. Verwende pro gespeichertem Wert ein eindeutiges `Flag`. Lege den Anfangszustand explizit fest, da beim Erstellen nicht jedes Element einen Callback auslöst.

| Methode | Verwendung | Rückgabe oder Änderung |
| --- | --- | --- |
| CreateLabel | Überschrift oder Status, optional Alignment = "Center" | `label:ChangeText("Bereit")` |
| CreateButton | Aktion bei Klick | Callback ohne benötigten Wert |
| CreateToggle | Ein und Aus, optional Subtext | boolean, `toggle:SetValue(true)` |
| CreateSlider | Limits und Increment bestimmen Bereich und Schritt | Zahl, `volume:SetValue(75)` |
| CreateInput | Textfeld mit Placeholder | Zeichenfolge, `input:SetValue("Samir")` |
| CreateKeybind | Tastenname als Default | Callback beim Tastendruck, `key:SetKey("F6")` |
| CreateDropdown | Choices als Liste, optional Multi | Einzelwert oder Liste, siehe unten |
| CreateSegments | Kurze Liste direkt sichtbarer Optionen | `preset:SetValue("High")` |
| CreateStepper | Plus und Minus mit Limits und Increment | `amount:SetValue(7)` |
| CreateProgress | Prozentanzeige von 0 bis 100 | `meter:SetValue(80)` |
| CreateColorPicker | Default als Color3 | Callback erhält Color3, `picker:SetValue(Color3.fromRGB(90, 160, 255))` |
| CreateLog | Verlauf mit Höhe Size und Startliste Default | AddEntry, RemoveEntry und Clear |

### Status, Eingaben und Benachrichtigungen

~~~lua
local status = right:CreateLabel({ Text = "Bereit" });
local log = right:CreateLog({ Size = 100, Default = { "Start" } });
local toggle = left:CreateToggle({
    Text = "Hinweise",
    Subtext = "Zeigt eine Nachricht beim Testen.",
    Default = true,
    Flag = "show_notices",
});
local input = left:CreateInput({
    Text = "Name",
    Placeholder = "Dein Name",
    Default = "Buried",
    Callback = function(value) status:ChangeText(value); end,
});
local test = left:CreateButton({
    Text = "Test",
    Callback = function()
        log:AddEntry("Test");
        if toggle.Value then library:Notify("Bereit", 3, "Buried"); end;
    end,
});
~~~

`library:Notify(message, duration, title)` verwendet Sekunden. Mit `notice:Dismiss()` kannst du eine gespeicherte Benachrichtigung vorzeitig schließen. Der Log gibt bei `AddEntry` den Eintrag zurück. Entferne Einträge per Index mit `log:RemoveEntry(1)` oder leere den Verlauf mit `log:Clear()`.

### Dropdown und Mehrfachauswahl

~~~lua
local season = left:CreateDropdown({
    Text = "Season",
    Choices = { "Summer", "Winter" },
    Default = "Winter",
    Callback = function(value) status:ChangeText(value or "Keine Auswahl"); end,
});
season:AddOption("Spring");
season:RemoveOption("Summer");
season:SetOptions({ "Spring", "Winter" }, true);
season:SetValue("Winter");
local effects = left:CreateDropdown({
    Text = "Effects",
    Multi = true,
    Choices = { "Snow", "Stars", "Glow" },
    Default = { "Snow" },
    Callback = function(values) status:ChangeText(table.concat(values, ", ")); end,
});
~~~

Bei Multi sind Default und Wert Listen. Die Auswahl im Beispiel ändert nur den Statustext. Verbinde eigene Effekte im Callback. Bei Dropdown, Stepper, Segments und Progress unterdrückt der zweite Parameter `true` bei SetValue den Callback.

### Presets und Farben

~~~lua
local amount = right:CreateStepper({
    Text = "Level",
    Limits = { 0, 10 },
    Increment = 1,
    Default = 5,
    Callback = function(value) meter:SetValue(value * 10); end,
});
local preset = right:CreateSegments({
    Text = "Preset",
    Choices = { "Low", "Mid", "High" },
    Default = "Mid",
    Callback = function(value)
        local levels = { Low = 2, Mid = 5, High = 9 };
        amount:SetValue(levels[value]);
    end,
});
local picker = right:CreateColorPicker({
    Text = "Farbe",
    Default = Color3.fromRGB(90, 160, 255),
    Callback = function(color) status:ChangeText(color:ToHex()); end,
});
~~~

### Kontextmenüs

Rechtsklick auf den Test-Button öffnet ein Unterfenster. Verwende bei dessen Visibility-Funktion den Punkt.

~~~lua
local popup = library:CreateSubWindow({
    Title = "Aktionen",
    Size = UDim2.fromOffset(192, 106),
    Draggable = true,
});
popup:CreateButton({
    Text = "Log leeren",
    Callback = function()
        log:Clear();
        popup.Visibility(false);
    end,
});
test:AssignSub(popup);
~~~

## Tools

Die [Galerie](example.luau) und die [Base](rell_seas_base.luau) enthalten bereits den Tab **Tools**. Bei deutscher Sprache heißt er **Werkzeuge**. Für ein eigenes Fenster legst du erst die normalen Elemente an und rufst anschließend vor dem Laden eines Profils und vor `window:Show()` diese Zeile auf.

~~~lua
window:CreateTools();
~~~

Wenn du bereits ein Theme-Dropdown mit allen Einträgen aus `library.Themes` hast, übergib es als Argument wie in `window:CreateTools(theme)`. So zeigt das Dropdown beim Bearbeiten der Farben automatisch Custom an. Ein erneuter Aufruf gibt denselben Tab zurück.

### Favoriten

Klicke mit der rechten Maustaste auf eine Zeile, um sie anzuheften oder zu entfernen. **Schnellzugriff** springt zum Tab und markiert die Zeile kurz. **Favoriten bearbeiten** bietet eine durchsuchbare Mehrfachauswahl. Nutze sie auf Touchscreens und bei Elementen, deren Rechtsklick bereits ein Kontextmenü öffnet. Die Liste enthält Elemente außerhalb des Werkzeuge-Tabs. Gespeicherte Einträge verwenden den ursprünglichen Tabnamen und die Beschriftung. Nach einer Umbenennung musst du den Eintrag eventuell erneut anheften.

### Tastenbelegung

Die Liste zeigt die registrierten Keybinds. Klicke auf eine Zeile und drücke die neue Taste. Esc oder Backspace behält die bisherige Belegung. Ein ! kennzeichnet mehrfach verwendete Tasten. Weise einer der Aktionen eine andere Taste zu, wenn nur eine davon reagieren soll. Für die Speicherung braucht jeder Keybind sein eigenes Flag.

### Design-Editor

Wähle die Farbe für Akzent, Hintergrund, Karten, Text oder Icons. Änderungen aktivieren die Palette Custom und erscheinen direkt am Fenster. Die übrigen Farben stammen aus Default. Ein Wechsel zu einem anderen Theme lässt die eigene Palette für später erhalten. **Farben zurücksetzen** stellt die fünf Ausgangsfarben wieder her. Die Winterdekoration bleibt unabhängig davon.

### Hinweise und Leistungsmodus

Nach etwa einer halben Sekunde über einem Element erscheint dessen Tooltip. Ohne eigenen Text nutzt Buried den Untertitel oder die Beschriftung. Ergänze zum Beispiel einen Button mit einem eigenen Hinweis.

~~~lua
left:CreateButton({
    Text = "Testmeldung",
    Tooltip = "Zeigt drei Sekunden lang eine Nachricht.",
    Callback = function() library:Notify("Bereit", 3, "Buried"); end,
});
~~~

Der Leistungsmodus pausiert die Schneeflocken und reduziert Übergänge bei Suche, Hinweisen und Farbwechseln. Die statische Weihnachtsdekoration bleibt sichtbar. Wenn du bereits das Intro überspringen willst, setze `PerformanceMode = true` direkt in CreateWindow. Das Profil lädt erst nach der Fenstererstellung. `Tooltips = false` schaltet Hinweise von Anfang an aus.

Speichere in der Base das ausgewählte Profil nach den Änderungen. Die Galerie zeigt die Funktionen ohne eigene Profilverwaltung. Die Tools belegen die Flags `buried_favorites`, `buried_tips`, `buried_performance` und `buried_color_*`. Verwende für eigene Elemente andere Namen.

## Profile

In der Base öffnest du den Tab **Config**.

1. Namen eingeben und **Create Config** drücken. Der Name darf höchstens 64 Bytes lang sein. Vermeide reservierte Dateinamen, Pfadzeichen und Punkte am Ende.
2. Profil auswählen. **Save Config** schreibt den aktuellen Stand. **Load Config** stellt ihn wieder her.
3. Zum Umbenennen Profil auswählen, Zielnamen eingeben und **Rename Config** drücken. **Refresh List** liest den Ordner neu ein.
4. **Set Autoload** lädt das gewählte Profil beim nächsten Start. **Disable Autoload** entfernt diese Zuordnung. Ein gespeichertes Theme kann Default beim Start ersetzen.
5. **Delete Config** innerhalb von fünf Sekunden zweimal drücken. Beim Löschen des Autoload-Profils wird Autoload deaktiviert.

Die Base behält für bestehende Profile den Ordner `Lunal/RellSeas` bei. Dort liegen eine JSON-Datei je Profil und bei aktivem Autoload `autoload.txt`. **Reset Menu** setzt Theme und Menütaste auf Default und RightShift. Speichere das Profil anschließend, wenn diese Werte beim nächsten Laden gelten sollen.

### Eigene Profile

~~~lua
library.Paths.Folder = "Buried";
library.Paths.Secondary = "Gallery";
library.Paths.Data = "Winter";
left:CreateButton({ Text = "Speichern", Callback = function() library:Save(); end });
left:CreateButton({ Text = "Laden", Callback = function() library:Load(); end });
~~~

Das Beispiel schreibt `Buried/Gallery/Winter.json`. Lege alle Elemente vor Load an. Nur registrierte Flags werden zugeordnet. Beim Laden können Callbacks ausgelöst werden. Für eigene JSON-Daten stehen `library:SaveExternal("notes", data)` und `library:LoadExternal("notes")` im Unterordner External zur Verfügung.

## Themes und Manager

Wechsle die Palette mit `library.Theme = "Crystal";`. Alle verfügbaren Namen findest du über `pairs(library.Themes)`. Binde eigene UI-Objekte mit `library:Register(frame, { BackgroundColor3 = "Background" })` ein. Mit `library:Unregister(frame)` löst du die Bindung. Nach manuellen Änderungen an der Palette aktualisiert `library:RefreshTheme(true)` die Farben sofort.

`library.Setup` stellt den Manager bereit. Basics liefert die Dienste, InputRecorder verarbeitet Tasten und File kapselt Dateizugriffe. Sammle eigene Verbindungen, Instanzen oder Aufräumfunktionen in einem Maid.

~~~lua
local maid = library.Setup:Maid().new();
maid:GiveTask(function() print("UI beendet"); end);
left:CreateButton({
    Text = "Beenden",
    Callback = function()
        maid:DoCleaning();
        window:Exit();
    end,
});
~~~

## Fehlersuche

| Symptom | Prüfung |
| --- | --- |
| Altes Design sichtbar | Alte Instanz beenden und aktuelle Example neu starten. Eine Standalone-Datei enthält ihre eigene Library und aktualisiert sich nicht über GitHub. |
| Keine Schneeflocken | Prüfe Christmas beim Erstellen. Ein späterer Theme-Wechsel ändert nur die Farben. |
| Falsches Theme beim Start | Autoload prüfen und bei Bedarf Default im Profil speichern. |
| Fenster fehlt | Bei DeferShow den Aufruf Show prüfen. Nach dem Ausblenden die festgelegte Menütaste nutzen. |
| Wert fehlt nach dem Laden | Flag, Profilname, Pfad und Dateizugriff prüfen. Verwende pro Element einen eigenen Flag-Namen. |
| Text bleibt englisch | Den genauen Originaltext inklusive Großschreibung in Translations aufnehmen. |
