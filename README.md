# Zaawansowana praca z GitHub Copilot (Coders Lab)

## Aktualizacja (10.12.2026): nowe slajdy o długim kontekście i modelach lokalnych

- [Context rot (animacja)](https://devpowers.com/szkolenia/coderslab/github-copilot-2026-12/Prezentacja_01b_Jak_dzialaja_LLM.html#11): jak jakość spada wraz z długością kontekstu, z aktualnymi wynikami GPT-5.6 Sol, Claude Opus 5 i Gemini 3.7 Flash, i dlaczego lepiej cofać niż poprawiać.
- [1M tokenów: większe okno, słabsza uwaga](https://devpowers.com/szkolenia/coderslab/github-copilot-2026-12/Prezentacja_01b_Jak_dzialaja_LLM.html#12) oraz [7 zasad pracy z agentem](https://devpowers.com/szkolenia/coderslab/github-copilot-2026-12/Prezentacja_01b_Jak_dzialaja_LLM.html#14).
- [Modele lokalne (prezentacja opcjonalna)](https://devpowers.com/szkolenia/coderslab/github-copilot-2026-12/Prezentacja_02b_Modele_lokalne.html): co zmieści się w pamięci, sprzęt i szybkość ze zmierzonymi wynikami M5 Max, jakość 4 vs 8 bitów i wielu agentów naraz.

## Aktualizacja (9.12.2026): transkrypcja i podsumowanie sesji z 7.12

Dodaliśmy materiały z naszej sesji z 7 grudnia:

- [Transkrypcja sesji](course-materials/session-notes/2026-12-07-sesja-PL/transkrypcja-sesji-2026-12-07.md) - pełny zapis z godzinami, imiona uczestników usunięte.
- [Podsumowanie sesji](course-materials/session-notes/2026-12-07-sesja-PL/podsumowanie-sesji-2026-12-07.md) - co omówiliśmy, sprostowania i uzupełnienia, GitHub vs Azure DevOps oraz ćwiczenia do samodzielnego wykonania.

**Materiały szkoleniowe: [devpowers.com/szkolenia/coderslab/github-copilot-2026-12](https://devpowers.com/szkolenia/coderslab/github-copilot-2026-12/)**

- [Zakres i wszystkie materiały](https://devpowers.com/szkolenia/coderslab/github-copilot-2026-12/index.html#prezentacje)
- [Prezentacje](https://devpowers.com/szkolenia/coderslab/github-copilot-2026-12/index.html#prezentacje)
- [Biblioteka promptów](https://devpowers.com/szkolenia/coderslab/github-copilot-2026-12/prompty.html) · [Ćwiczenia](https://devpowers.com/szkolenia/coderslab/github-copilot-2026-12/cwiczenia.html) · [Checklisty](https://devpowers.com/szkolenia/coderslab/github-copilot-2026-12/checklisty.html) · [Słownik AI](https://devpowers.com/szkolenia/coderslab/github-copilot-2026-12/slownik-ai.html)
- [Wyniki ankiety przed szkoleniem](https://devpowers.com/szkolenia/coderslab/github-copilot-2026-12/raport-przed.html) · [Odpowiedzi na pytania ze szkolenia](https://devpowers.com/szkolenia/coderslab/github-copilot-2026-12/pytania.html)

To repozytorium dla uczestników warsztatu "Zaawansowana praca z GitHub Copilot" (Coders Lab) - 7 grudnia 2026, online, 13:00-17:00 (Europe/Warsaw), z przerwą 15:00-15:15.

Głównym narzędziem warsztatu jest **GitHub Copilot w VS Code** (Copilot CLI jest opcjonalny). Wszystkie ćwiczenia wykonasz w samym VS Code z Copilot Chat - budowanie i uruchamianie aplikacji nie jest wymagane.

Co znajdziesz w tym repozytorium:

- `app/` - gotowa aplikacja ćwiczebna `TodoApp` w architekturze Clean Architecture (.NET 10, Angular 22, SQLite), celowo pozbawiona pliku `app/AGENTS.md`, aby przećwiczyć przygotowanie nieudokumentowanego repozytorium do pracy z agentami.
- `course-materials/` - biblioteka materiałów dodatkowych do wykorzystania po szkoleniu, obejmująca m.in. Claude Code, OpenAI Codex CLI i inne narzędzia agentowe, przykłady konfiguracji, hooków, CI/CD oraz gotowe prompty.

Po szkoleniu możesz też przećwiczyć pełny proces budowania nowej aplikacji od zera (PRD -> ADR -> plan -> implementacja), korzystając z gotowych zasobów w `assets/` i promptów w `course-materials/`.

## Aplikacja ćwiczebna (`app/`)

Rozwiązanie `app/TodoApp.slnx` składa się z następujących warstw:

- `app/src/Domain/` - encje, typy wartości, wyjątki i reguły domenowe.
- `app/src/Application/` - przypadki użycia (komendy, zapytania, walidacja, interfejsy).
- `app/src/Infrastructure/` - dostęp do danych (EF Core + SQLite) i tożsamość.
- `app/src/Web/` - API ASP.NET Core oraz aplikacja kliencka Angular 22 w `app/src/Web/ClientApp/`.
- `app/src/AppHost/`, `app/src/ServiceDefaults/`, `app/src/Shared/` - uruchomienie przez .NET Aspire, wspólna konfiguracja i elementy współdzielone.
- `app/tests/` - testy jednostkowe (`Domain.UnitTests`, `Application.UnitTests`), integracyjne, funkcjonalne i akceptacyjne.

Budowanie i uruchamianie aplikacji jest opcjonalne. Jeśli masz lokalnie .NET 10 SDK oraz Node.js i chcesz dodatkowo zweryfikować kod lokalnie, użyj poniższych komend (po jednej na raz):

```powershell
dotnet build app/TodoApp.slnx
```

```powershell
dotnet test app/tests/Application.UnitTests
```

Dla klienta Angular (w PowerShell 5.1 nie działa `&&`, więc wpisuj komendy osobno; w Bash lub PowerShell 7 możesz połączyć je przez `&&`):

```powershell
Set-Location app/src/Web/ClientApp
```

```powershell
npm ci
```

```powershell
npm run build
```

## Pierwsze kroki (Windows / VS Code)

Sklonuj repozytorium lokalnie (jeśli chcesz wypchnąć własne zmiany na GitHuba, możesz najpierw utworzyć [własnego forka na GitHubie](https://github.com/LucasMatuszewski/coderslab-github-copilot-2026-12/fork) i użyć jego adresu HTTPS). Otwórz PowerShell w katalogu, w którym chcesz trzymać projekt, i uruchom polecenia po kolei:

```powershell
git clone https://github.com/LucasMatuszewski/coderslab-github-copilot-2026-12.git
```

```powershell
Set-Location coderslab-github-copilot-2026-12
```

```powershell
git switch -c feat/my-workshop
```

```powershell
code app
```

Każde polecenie znajduje się w osobnym bloku, ponieważ Windows PowerShell 5.1 nie obsługuje operatora `&&`, a długie wklejane polecenia łatwo uszkodzić. Na ćwiczeniach otwieraj w VS Code sam folder `app/` (`code app` albo **File > Open Folder**) i potwierdź zaufanie do folderu: wtedy `app/` jest dla Copilota osobnym repozytorium bez instrukcji dla agentów, tak jak wiele repozytoriów w Twoim zespole. Jeśli korzystasz opcjonalnie z Copilot CLI, uruchamiaj go z folderu `app/`. Zanim przekażesz agentowi jakiekolwiek dane lub klucze, przeczytaj sekcję [Zasady bezpieczeństwa i granice](#zasady-bezpieczeństwa-i-granice).

## Biblioteka materiałów dodatkowych

Katalog `course-materials/` zawiera obszerną bibliotekę pełnych promptów, danych syntetycznych, checklist, przykładowych konfiguracji oraz materiałów o innych narzędziach agentowych (w tym **Claude Code** i **OpenAI Codex CLI**). To baza do lektury i wdrożeń po szkoleniu, a nie lista narzędzi wymaganych na warsztacie. [Pełne historyczne prompty](course-materials/Prompt%20examples/) są zachowane bez skrótów - starsze informacje o produktach, licencjach i komendach warto zweryfikować przed użyciem. Podczas pracy nad aplikacją w `app/` agent nie powinien samodzielnie przeglądać `course-materials/`: znajdujące się tam pliki PRD, ADR i instrukcje to przykłady, a nie wymagania tego projektu. Otwieraj konkretny plik tylko wtedy, gdy sam o to poprosisz.

Biblioteka zawiera również **archiwalne materiały z wcześniejszych szkoleń (m.in. Claude Code i Codex)**: [notatki](course-materials/Course%20INDEX%20-%20AI%20in%20Programming.md), [quiz](course-materials/quizzes/day-1-anonymous-ai-basics-quiz.md), [przykłady konfiguracji](course-materials/agent-configs/claude/) oraz [słownik PDF](course-materials/AI%20dla%20Programist%C3%B3w%20-%20S%C5%82ownik%20przed%20szkoleniem.pdf). Traktuj je jako źródła do ponownego użycia po warsztacie, **nie jako bieżącą konfigurację tego szkolenia**. Przed uruchomieniem sprawdź i dostosuj przykładowe ustawienia oraz skrypty.

Mapę całej biblioteki znajdziesz w [przewodniku po materiałach](course-materials/COURSE-GUIDE.md). Opcjonalny skill `course-coach` (po instalacji poleceniem `npx --yes skills@latest experimental_install`, jeśli środowisko pozwala na `npx`) wyjaśnia pojęcia, wskazuje materiały, buduje plan nauki po szkoleniu oraz tworzy fiszki i quizy - poproś agenta: "Użyj course-coach: ...".

Wybierz materiał pod zadanie:

- **Prompty i planowanie (m.in. opcjonalne ćwiczenie od zera po szkoleniu):** [PRD](course-materials/Prompt%20examples/PRD-electronics-returns-complains-app.md), [ADR](course-materials/Prompt%20examples/ADR-generation-typescript-vercel-ai-sdk.md), [plan implementacji](course-materials/Prompt%20examples/Plan-SubAgents-matrix-dependency-map.md), [propozycja skilla do planowania](https://github.com/EdukeyTeam/agent-toolbox/pull/28) (otwarty PR).
- **Konfiguracje agentów:** [ustawienia, uprawnienia, profile i skróty Bash/PowerShell](course-materials/agent-configs/).
- **Codex na Windows (materiał dodatkowy):** [konfiguracja i smoke test](course-materials/agent-configs/codex/WINDOWS-QUICKSTART.md), [sandbox i znane ograniczenia](course-materials/Research/codex-sandbox-facts-and-limitations-2026-11-06.md).
- **Hooki i zatwierdzanie operacji:** [ochrona plików i przykłady hooków](course-materials/hooks-example/), [Context7](course-materials/hooks-example/context7/), [uprawnienia a hooki](course-materials/hooks-example/context7/permissions-vs-hooks.md).
- **CI/CD i code review:** [przegląd przykładów](course-materials/cicd-headless/), [przegląd kodu agentem w różnych systemach CI](course-materials/cicd-headless/agent-review/), [PR-Agent i Qodo](course-materials/cicd-headless/PR-Agent-Qodo/), [Codex i Bitbucket](course-materials/cicd-headless/codex-bitbucket/).
- **Ćwiczenia i lektury dodatkowe:** [dane syntetyczne](course-materials/exercise-data/), [workflow agentowe i oszczędzanie tokenów](course-materials/Research/agent-workflows-and-token-budget-2026-10-24.md).

Wszystkie przykłady są opcjonalne: samo sklonowanie repozytorium nie instaluje żadnych hooków ani profili. Zanim cokolwiek uruchomisz, sprawdź instrukcję danego materiału, wersję narzędzia oraz politykę swojej organizacji.

## Zasady bezpieczeństwa i granice

Używaj wyłącznie danych syntetycznych. Nie wklejaj ani nie dodawaj do repozytorium sekretów, kluczy API, prywatnych zgłoszeń, danych klientów, danych osobowych ani firmowego kodu produkcyjnego. Zanim przekażesz kontekst agentowi, sprawdź politykę swojej organizacji i zakres dostępu. Przeglądaj każdy diff, wynik testów i uprawnienia proponowanych narzędzi. Nigdy nie osłabiaj ani nie usuwaj testów, aby ukryć niedokończone lub błędne działanie.

Dostępność agentów w chmurze, serwerów MCP, narzędzi CLI oraz puli AI Credits zależy od planu i polityk organizacji. Agent w IDE i agent w chmurze to oddzielne środowiska. Funkcje w edytorze mogą różnić się od CLI oraz innych IDE. Komendy i ustawienia narzędzi zmieniają się szybko, dlatego weryfikuj je w aktualnej dokumentacji dostawcy.

Prowadzący: Łukasz Matuszewski · [LinkedIn](https://www.linkedin.com/in/lukaszmatuszewski/) · [X](https://x.com/mrLumatic)
