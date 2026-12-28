# UI language

How `writing-jira-issues` writes UI text when the product's users see another language than English. It applies in every such project, also when older issues there write UI text in another way.

Write the issue in English. Each UI label, action and message gets an English name, and the text users see follows in brackets at the first mention, so that every reader can follow the issue and a tester can still find the text on the screen. After that, use only the English name.

A label is a button, menu item, title, field, row state or tag. A message is an error, validation, notice or reason the system shows. An action counts when its name is on the screen, such as a button or a menu item. An action that the issue only describes ("the user adds a line by hand"), domain terms and all other words are in English only.

**Take the English name from the product; never translate an existing text yourself.** Use the first of these that exists:

1. **The product's English text**, from its translation files or its server-side language code.
2. **The code identifier**, where the product has no English text: the action, command, enum member, setting, entity or field the text belongs to, as a developer would search for it. For a message that belongs to nothing else, its translation key. A product whose UI exists only in another language gets all its English names this way.
3. **No English name**, where the product has neither: the users' text alone, and the English sentence around it says what it means.

| English name | First mention | Every later mention |
|---|---|---|
| Product's English text, label or action | Both bold: **Grant exemption** (**Vrijstelling verlenen**) | **Grant exemption** |
| Product's English text, message | Both quoted in full: "Date must not be in the future" ("Datum mag niet in de toekomst liggen") | "Date must not be in the future" |
| Code identifier | Identifier in backticks, the users' text in brackets: `ExemptionStatus.Pending` (In behandeling). A message quoted in full: `DateInFuture` ("Datum mag niet in de toekomst liggen") | `ExemptionStatus.Pending` |
| None | The users' text, bold for a label and quoted for a message, inside a sentence that explains it: the check stops with "Adres onbekend", the message that the address was not found | "Adres onbekend" |

**Example input** — text a user types or says — is not a product text, so it has no English name to look up. Explain it in English with the users' text quoted in brackets: "two weeks" ("twee weken"). Later mentions use "two weeks". That English only explains the input, so it carries no mark.

**Three places do not follow the first-mention rule.** The issue title uses only the English name, and it does not count as a first mention: `GrantExemption`, never `GrantExemption` (Vrijstelling verlenen). The Copy & i18n table gives every language for each key, also for a text mentioned earlier. In Steps to reproduce, example input has the users' text with it every time, because a tester has to type it exactly: "two weeks" ("twee weken").

**Copy every text and identifier from the product, character for character,** including placeholders such as `{0}`. Texts are in its translation files or its server-side language code; identifiers are in the code. For a screen that was removed or changed, read them as they were before that change.

**A new text that the issue introduces is a draft.** Write it in every UI language the product has, and mark each drafted text *(to review)* directly after it: **Grant exemption** *(to review)* (**Vrijstelling verlenen** *(to review)*). Where the product has no English text, the new key is its English name: `ExemptionGranted` ("Vrijstelling verleend" *(to review)*).

**Count the first mention separately in the full draft and in the issue body.** The body of a Story leaves out everything in Background/context after the first paragraph, and the body of a Bug leaves out the whole section. A text introduced there would reach the body without the users' text. Each time you cut the body, read it from the top and add the users' text at the first mention of every label, action, message and example input. The body then differs from the draft at that point. That is intended, and no reviewer reports it.
