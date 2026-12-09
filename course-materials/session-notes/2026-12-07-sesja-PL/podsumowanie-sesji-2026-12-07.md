# Podsumowanie sesji 7.12.2026 - Zaawansowana praca z GitHub Copilot

Sesja online, 13:00-17:30, po polsku. Pełna transkrypcja jest w pliku [transkrypcja-sesji-2026-12-07.md](transkrypcja-sesji-2026-12-07.md). Imiona uczestników zostały w niej usunięte.

Materiały kursu:
https://devpowers.com/szkolenia/coderslab/github-copilot-2026-12/

Ćwiczenia, których nie zdążyliśmy zrobić na żywo:
https://devpowers.com/szkolenia/coderslab/github-copilot-2026-12/cwiczenia.html

## Co omówiliśmy

1. **Tryby pracy i harness.** Model jest koniem, a harness to uprząż: Copilot, Claude Code i Codex to różne harnessy nad podobnymi modelami. Domyślny w VS Code jest harness Copilot (ten sam runtime co Copilot CLI). Harness Local jest wycofywany: oznaczony jako przestarzały w VS Code 1.146, usunięty w lutym 2027. Agents window to nowy widok, w którym agent jest w centrum, a edytor staje się opcjonalny. Sesje agentów działają w tle, tak jak sesje tmux.
2. **Copilot CLI.** Sesje, tryb interaktywny i headless (`copilot -p "..."`), shell mode `!`, `/rewind` i checkpointy, uprawnienia (manualne, Assisted, Allow all tylko w CI). Na Windows CLI wymaga PowerShell 7.
3. **Jak działa LLM i dlaczego czasem "nie działa":**
   - **Knowledge cutoff:** model "wyjechał na wyprawę polarną" w dniu zakończenia treningu.
   - **Model jest bezstanowy:** przy każdej wiadomości "urzędnik" wysyła mu całą teczkę od nowa, dlatego okno kontekstowe się zapełnia.
   - **Tokeny, nie litery:** to samo zdanie po polsku to ok. 31 tokenów, po angielsku ok. 19. Polski tekst zajmuje więcej kontekstu i kosztuje więcej.
   - **Context rot i lost in the middle:** informacje ze środka długiej sesji giną. Najważniejsze rzeczy podawaj na początku, a jedna sesja to jeden temat.
   - **Cofnij zamiast poprawiać:** poprawka to mały fragment zagubiony między błędnymi krokami. Lepiej użyć `/rewind` albo edytować złą wiadomość.
   - **`/context` w CLI:** ok. 10% okna jest zajęte, zanim napiszesz pierwszy prompt (system prompt i narzędzia).
   - **Compaction:** po zapełnieniu okna sesja jest streszczana, a szczegóły giną.
   - **Logi sesji:** zapisują się jako pliki JSONL. Agent może je przeanalizować, np. pod kątem kosztów albo błędów.
4. **Przygotowanie repozytorium:**
   - AGENTS.md jako wspólny plik dla wszystkich agentów, `copilot-instructions.md` dla reguł tylko dla Copilota, instrukcje na poziomie użytkownika.
   - `/init` opisuje rzeczy oczywiste. Instrukcje są na to, czego agent nie wyczyta z kodu: konwencje, workflow, polecenia build i test.
   - Bez wersji, bez reguł "na wszelki wypadek", krótko (ok. 200 linii to wskazówka).
   - Spec-driven development: PRD, potem ADR, potem plan.
5. **Orkiestracja i subagenci:**
   - Silny model (np. Opus) decyduje, a tańsze modele (np. GPT-6 Luna, Haiku) czytają i piszą: "menedżer decyduje, wykonawcy wykonują".
   - Płacisz głównie za czytanie, nie za pisanie, więc research i przeszukiwanie warto delegować do subagenta na tańszym modelu.
   - W Copilocie delegacja odbywa się natywnym narzędziem `task`.
6. **Skills:**
   - Skill to program napisany pół po angielsku, pół w kodzie (instrukcje plus skrypty).
   - Źródła: skills.sh, `npx skills add`. Przed instalacją czytaj skany bezpieczeństwa.
   - `skills-lock` commitujemy jak `package-lock.json`, a zainstalowane kopie ignorujemy jak `node_modules`.
   - Dobry nawyk: po udanej sesji poproś agenta, żeby zamienił ją w skill. Zwykle trzeba 2-5 iteracji.
7. **Context7 i dokumentacja:** kolejność szukania to `--help` narzędzia, potem Context7, a wyszukiwanie w sieci deleguj do subagenta.
8. **Pull Request i code review:** agent tworzy PR przez `gh`. Copilot code review na GitHubie ma poziomy Lite i Balanced. Review w CI można robić agentami w trybie headless.
9. **Legacy:** Repomix, mapa repozytorium, graf kodu i lokalny RAG do dokumentacji.
10. **Modele i koszty:** wykres wysiłku rozumowania pokazuje, że powyżej medium/high zysk jakości jest niewielki, a koszt rośnie. Porównania modeli: Artificial Analysis, LMArena.
11. **Hooks:** deterministyczne sprawdzenia przed i po akcji agenta, np. blokada wycieku sekretów.

## Sprostowania i uzupełnienia

Kilka rzeczy powiedziałem na szkoleniu nieprecyzyjnie. Aktualny stan (grudzień 2026):

- **Copilot Fusion:** do **31.12.2026** płatne plany mają w Fusion 30% zniżki na koszt modeli (dokumentacja GitHub, stan na 9.12.2026). Fusion rozlicza każdy faktycznie użyty model według jego stawki; poziomy High i Max mogą użyć kilku modeli do jednego zadania, więc kosztują więcej niż Standard.
- **Tryb Plan nie jest wycofywany.** `/plan` działa w harnessie Copilot: po planie możesz wybrać Implement, **Approve Plan Only** (sam plan, bez zmian w kodzie) albo Autopilot. Wycofywany jest harness Local.
- **Custom agents (`.agent.md`) nie są wycofywane.** W harnessie Copilot dostały nowe pola: `model`, `reasoning-effort`, `skills`, `hooks`. Tylko `handoffs` i `agents:` działają wyłącznie w Local. Subagenci tworzeni ad hoc są dobrym domyślnym wyborem, ale `.agent.md` nadal ma sens dla powtarzalnych ról.
- **Skill uruchamiany tylko ręcznie:** w nagłówku SKILL.md ustaw `disable-model-invocation: true`. Wtedy model nie wywoła go sam, a Ty możesz go uruchomić z menu `/`.
- **Limit długości instrukcji:** ok. 200 linii to dobra praktyka, nie twardy limit narzędzia.
- **Zagnieżdżone AGENTS.md w podfolderach** są w VS Code eksperymentalne. Reguły dla ścieżek najlepiej zapisać w `.github/instructions/*.instructions.md` z polem `applyTo`, np. osobno dla `**/*.cs` i `**/*.ts`.
- **Harnessy Claude i Codex w VS Code:** w firmach są domyślnie zablokowane przez ustawienia zarządzane (`vscode.allowedHarnesses`, VS Code 1.147+). Nie stosują też zarządzanych przez Copilot uprawnień, sandboxa ani polityk MCP. Zanim z nich skorzystasz, sprawdź politykę firmy (`Developer: Policy Diagnostics`).
- **1 mln tokenów** to ok. 750 tys. słów po angielsku, ale tylko ok. 380 tys. słów po polsku.

## GitHub vs Azure DevOps (temat, na który zabrakło czasu)

- Microsoft rozwija nowe funkcje agentowe głównie w GitHubie: Coding Agent, sesje w chmurze, Spaces. Nie ogłosił jednak wycofania Azure DevOps.
- **Copilot code review dla Pull Requestów w Azure Repos** jest dostępny (GA od listopada 2026):
  - poziomy Lite i Balanced
  - włącza go administrator przełącznikami na poziomie organizacji, projektu i repozytorium oraz polityką brancha
  - **koszt idzie na powiązaną subskrypcję Azure**, a nie na kredyty Copilota
  - dane mogą być przetwarzane poza regionem UE
- **Serwer MCP Azure DevOps** (zdalny, GA, dla organizacji opartych na Entra ID) daje agentowi dostęp do work items i Pull Requestów. Prostszą alternatywą jest CLI `az devops`.
- **Coding Agent uruchamiany z Azure Boards** działa tylko z repozytoriami na GitHubie. Możliwy jest model hybrydowy: kod na GitHubie, Boards i Pipelines w Azure DevOps, powiązania przez `AB#123`.
- **Sesje w chmurze** wymagają repozytorium na GitHub.com. Lokalni agenci (VS Code, CLI) działają z każdym zdalnym repozytorium Git, także z Azure Repos.

## Zadania do zrobienia samodzielnie

Wszystkie ćwiczenia działają w samym VS Code z Copilot Chat, na aplikacji `app/` z tego repozytorium.

1. **Instrukcje repozytorium:** napisz AGENTS.md dla `app/`. W nowej sesji sprawdź w References, czy plik się wczytał.
2. **Plan:** użyj `/plan`, a potem **Approve Plan Only**. Zapisz plan w `docs/`.
3. **Orkiestrator i subagent:** zaimplementuj plan z testem jednostkowym, delegując przeszukiwanie kodu do tańszego modelu.
4. **Lokalny code review przed pushem:** w Source Control użyj "Code Review", a w CLI `/review`. Przejrzyj uwagi i napisz opis PR.
5. **Własny skill:** zamień workflow z zadania 1 albo 4 w skill w `.github/skills/` i użyj go do kolejnego zadania.
