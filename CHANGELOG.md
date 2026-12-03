# Changelog

Toutes les modifications notables de ce projet sont consignées ici.
Format inspiré de [Keep a Changelog](https://keepachangelog.com/fr/1.0.0/).

## [1.0.126] - 2026-12-03

- fix(grand-livre): le message d'annulation d'une suppression disparaît au bout de 30 secondes

## [1.0.125] - 2026-12-03

- ci: fige Flutter à la version 3.44.8 pour que la publication ne soit plus bloquée
- fix(synchro): l'appli demande quelle version garder au lieu de trancher à la date, et n'écrase plus le serveur

## [1.0.124] - 2026-10-22

- feat(dashboard): un double-clic sur une carte de compte ouvre ses transactions

## [1.0.123] - 2026-09-22

- fix(dashboard): élargit l'infobulle du graphique pour éviter les retours à la ligne

## [1.0.122] - 2026-09-22

- feat(icon,grand-livre): remplace l'icône par défaut par une tirelire ; filtre non pointées

## [1.0.121] - 2026-09-15

- ci: corrige l'installation du SDK Android (le paquet legacy tools n'existe plus)
- feat(simulation,récurrentes,grand-livre): échelle 500€, couleurs de comptes, création récurrente depuis une transaction

## [1.0.120] - 2026-09-12

- fix(simulation): repère 0€ visible (couleur ambre + étiquette)

## [1.0.119] - 2026-09-12

- feat(grand-livre): affiche le montant total des opérations filtrées

## [1.0.118] - 2026-09-12

- feat(ux): affiche le nombre de résultats sous chaque champ de recherche

## [1.0.117] - 2026-09-12

- fix(transactions): l'ancien report en masse tient maintenant compte de la remarque

## [1.0.116] - 2026-09-12

- feat(transactions): sélection multiple du grand livre pour une modification en masse ciblée

## [1.0.115] - 2026-09-12

- feat(tiers,simulation): renommage en masse des tiers, repère à 0€ sur le graphique

## [1.0.114] - 2026-09-10

- feat(ai): afficher le raisonnement en temps réel, compter les tokens, améliorer l'impression PDF et corriger le vérouillage PIN de la fenêtre IA

## [1.0.113] - 2026-09-09

- feat(ai): imprimer une réponse + corriger error_speech_timeout (Android)

## [1.0.112] - 2026-09-09

- fix(ai): redémarrer automatiquement la dictée vocale à chaque coupure

## [1.0.111] - 2026-09-09

- feat(budget,simulation): créer un scénario de simulation depuis le budget

## [1.0.110] - 2026-09-09

- fix(ai): corriger la locale de la dictée vocale et signaler l'absence de parole détectée

## [1.0.109] - 2026-09-08

- feat(ai): ajouter la dictée vocale dans la fenêtre Poser une question

## [1.0.108] - 2026-09-06

- feat(budget): recalcul basé sur les récurrentes des sous-catégories, remplacement manuel d'enveloppe, jauge à échelle propre

## [1.0.107] - 2026-09-05

- feat(budget): revenus attendus modifiable, détail des revenus, virement toujours compté en dépense

## [1.0.106] - 2026-09-05

- feat(budget): ordre alphabétique fixe, recalcul d'enveloppe, virements sortants comptés

## [1.0.105] - 2026-09-05

- fix(backup): charger les réglages avant de sauvegarder, pas après

## [1.0.104] - 2026-09-05

- feat(backup): nettoyer automatiquement les sauvegardes anciennes

## [1.0.103] - 2026-09-05

- docs: détailler le simulateur et le fractionnement dans le guide, export PDF

## [1.0.102] - 2026-09-05

- fix(ai): laisser l'IA se corriger avant d'abandonner sur une requête SQL

## [1.0.101] - 2026-09-05

- fix(simulation): remplacer le solde final supposé par un retour à l'équilibre

## [1.0.100] - 2026-09-04

- feat(simulation): dupliquer un scénario de simulation

## [1.0.99] - 2026-09-04

- feat(simulation): masquer les courbes de projection sans changement

## [1.0.98] - 2026-09-04

- docs: mettre à jour le README et le guide embarqué
- feat(recurring): augmentation annuelle par opération récurrente

## [1.0.97] - 2026-09-04

- docs: noter l'idée de synchronisation Drive/Dropbox dans la roadmap
- feat(simulation): un jeu de courbes par compte sélectionné
- fix(pin): mettre en pause le verrouillage auto quand une fenêtre est ouverte
- fix(recurring): déplacer les opérations en pause en bas de la liste

## [1.0.96] - 2026-09-03

- fix(ai): route to AI directly when configured, skip closed-vocabulary routing

## [1.0.95] - 2026-09-03

- feat(recurring,simulation): duplicate a recurring operation; refresh scenarios
- docs: note that commit subject lines leak into the in-app update dialog

## [1.0.94] - 2026-09-03

- fix(simulation): re-apply the assumed final balance every month, not once

## [1.0.93] - 2026-09-03

- feat(recurring,simulation): split a bill occurrence into installments; simulator assumed final balance
- fix(ai): default cloud model to a JSON-reliable option, not a reasoning model

## [1.0.92] - 2026-09-02

- fix(ci): wrap single-statement ifs in blocks to satisfy flutter analyze
- feat(simulation): make the projection trustworthy against real history
- feat(ai): understand solde mois par mois and partial tiers/catégorie names

## [1.0.91] - 2026-09-01

- feat(simulation): add long-term what if scenario simulator (phases 1+2)
- feat(ai): teach the SQL prompt to answer hypothetical impact/simulation questions

## [1.0.90] - 2026-09-01

- fix(ui): resize dialogs on orientation change instead of freezing at open
- fix(nl-query): recognize French gender agreement in period phrases
- feat(nav): collapse bottom nav to 4 items + overflow menu on narrow screens

## [1.0.89] - 2026-09-01

- fix(ai): strip reasoning-model chain-of-thought, give follow-ups history

## [1.0.88] - 2026-09-01

- fix(transactions): show full multi-line notes in the edit form
- fix(ai): surface cloud AI errors and fix web/Android ad-hoc dead end

## [1.0.87] - 2026-08-31

- fix(nl-query): recognize sur N mois/ans periods and income-by-month
- feat(ai): add interrupt button, tokens/s, and model name to question dialog
- feat(ai): add cloud AI backend option (OpenAI-compatible endpoint)
- feat(security): add configurable inactivity auto-lock
- feat(dashboard): show forecasted negative-balance date per account

## [1.0.86] - 2026-08-29

- feat(explorateur): add account filter, select-all/none, square bar corners

## [1.0.85] - 2026-08-28

- feat(tiers): add merge action to the payees screen

## [1.0.84] - 2026-08-28

- feat(explorateur): add spending explorer with cascading filters and stacked chart

## [1.0.83] - 2026-08-27

- fix(csv): fix garbled accents and multi-line notes in every CSV export

## [1.0.82] - 2026-08-27

- feat(transactions): export the current ledger view to CSV

## [1.0.81] - 2026-08-27

- fix(ci): add missing curly braces to fix flutter analyze failure
- feat(ai): export SQL-grounded answers to CSV, copy any answer to clipboard

## [1.0.80] - 2026-08-27

- fix(ai): add a second worked example to fix inconsistent sub-category rollup

## [1.0.79] - 2026-08-25

- fix(ui): fix intermittent failure to select an Autocomplete option

## [1.0.78] - 2026-08-24

- feat(ai): fix chat text selection, add edit-previous-question, copyable launch commands

## [1.0.77] - 2026-08-24

- fix(ai): fix data-access bugs in the full-SQL chat mode, enable text selection

## [1.0.76] - 2026-08-23

- feat(ai): turn the local AI dialog into a real multi-turn chat

## [1.0.75] - 2026-08-23

- fix(payees): auto-creation of a newly-typed payee did nothing when editing

## [1.0.74] - 2026-08-22

- IA locale : mode IA sur la version web (serveur llama.cpp externe)

## [1.0.73] - 2026-08-22

- feat(nl-query): local AI full-data access with SQL query engine

## [1.0.72] - 2026-08-21

- feat(transactions): auto-create payees, sortable/customizable ledger columns, undo delete
- docs(roadmap): add idea to maximize the desktop window on startup

## [1.0.71] - 2026-08-21

- feat(transactions): add Dupliquer to duplicate a ledger transaction

## [1.0.70] - 2026-08-18

- fix(balance): stop counting postdated transactions in solde actuel and outlook queries

## [1.0.69] - 2026-08-18

- fix(forecast): stop folding postdated transactions into today's balance

## [1.0.68] - 2026-08-14

- fix(voice): parse X euros Y spoken cents as X,Y€, not X,00€

## [1.0.67] - 2026-08-13

- ci(android): bump Gradle to 8.14.2 and AGP to 8.11.1
- feat(pin): grace period before re-locking on background (Android)

## [1.0.66] - 2026-08-07

- fix(recurring): count a transfer as income/expense for the totals bar

## [1.0.65] - 2026-08-07

- feat(nl-query): full database access for the local AI, editable system prompt

## [1.0.64] - 2026-08-07

- fix(nl-query): answer opérations récurrentes from the bill schedule, not the ledger

## [1.0.63] - 2026-08-07

- fix(update): actually trigger the pre-PIN update check

## [1.0.62] - 2026-08-07

- fix(dashboard): align spend-vs-planned bar chart windows on forecast day

## [1.0.61] - 2026-08-07

- feat(update): check for new version before the PIN prompt

## [1.0.60] - 2026-08-07

- fix(voice): don't let an already-matched account word also win payee

## [1.0.59] - 2026-08-07

- fix(voice): exclude hidden accounts from matching; share entry flow

## [1.0.58] - 2026-08-07

- debug(voice): show a live parsed preview in the dictation sheet

## [1.0.57] - 2026-08-07

- fix(voice): word-overlap account match; add conflict-check spinner

## [1.0.56] - 2026-08-07

- fix(android): duplicate transactions, silent save loss, voice account match

## [1.0.55] - 2026-08-07

- fix(dashboard): fix double-counted spend and widen the category bar chart

## [1.0.54] - 2026-08-07

- fix(ci): fix flutter analyze info-level lints that were failing the CI gate
- fix(forms): accept comma as decimal separator in every amount field
- feat(dashboard): add spent-vs-planned bar chart, toggleable with forecast
- feat(recurring): add amount field to record-occurrence dialog

## [1.0.53] - 2026-08-06

- feat(ledger): pause a transaction, sync amount edits to linked bill

## [1.0.52] - 2026-08-06

- feat(forecast): scrollable balance chart with real history, Tiers rename

## [1.0.51] - 2026-08-05

- fix(nl-query): show every matching transaction, not just the 5 biggest
- feat(settings): embedded user guide (Guide d'utilisation)

## [1.0.50] - 2026-08-05

- fix(test): skip openReadOnlyAdHocRepository tests on non-Windows CI
- feat(local-ai): generic ad-hoc query replaces the 8 fixed question kinds

## [1.0.49] - 2026-08-05

- feat(nl-query): recurring-only expenses, monthly breakdown, bulleted lists, diagnostic errors

## [1.0.48] - 2026-08-05

- feat(nl-query): bullet each transaction line in an answer's detail
- feat(android): voice entry for transactions, also from the dashboard

## [1.0.47] - 2026-08-05

- feat(android): voice entry for transactions
- fix(android): version label at the bottom of Paramètres was hidden behind the system nav bar

## [1.0.46] - 2026-08-04

- feat(webdav): bidirectional auto-sync on app resume/pause + version fallback

## [1.0.45] - 2026-08-04

- fix(webdav): show feedback when conflict resolution has nothing to ask

## [1.0.44] - 2026-08-04

- fix(android): version label wasn't visible - explicit Positioned, not implicit Stack alignment

## [1.0.43] - 2026-08-04

- feat(android): built-in WebDAV sync, replacing the third-party Autosync app

## [1.0.42] - 2026-08-04

- fix(app): key the PIN gate's Navigator so the screen actually advances

## [1.0.41] - 2026-08-04

- fix(test): stop nl_query_dialog_test.dart hanging on real file I/O

## [1.0.40] - 2026-08-04

- fix(pin): give the PIN gate's substitute screens their own Navigator/Overlay

## [1.0.39] - 2026-08-04

- feat(transactions): full ledger on Android too, widen web to a 2-month window

## [1.0.38] - 2026-08-04

- feat(transactions): show full ledger history on desktop instead of month-by-month

## [1.0.37] - 2026-08-03

- fix(local-ai): stop llama-server and free the model when the dialog closes
- feat(local-ai): free-form fallback + configurable GPU/context/host/port
- fix(state): notify listeners when a write-back finishes, not just when it starts
- fix(state): serialize db write-backs, stop error banner from shifting UI, surface save status
- fix(web): track sqlite3.wasm in git instead of a manual copy step
- ci: fix branch-build's Windows job too - same slash-in-name bug
- ci: fix branch-build artifact names containing a slash
- ci: add a manual branch-build workflow, separate from the release pipeline
- refactor(local-ai): talk to a llama-server.exe process instead of llama_cpp_dart FFI
- feat(nl-query): richer answers, fix biggest-expenses ranking, add outlook question
- feat(nl-query): natural language questions about spending/income/balances

## [1.0.36] - 2026-08-03

- fix(state): stop the Sauvegarde... indicator sticking on forever

## [1.0.35] - 2026-08-03

- fix(state): notify listeners when a write-back finishes, not just when it starts

## [1.0.34] - 2026-08-03

- fix(state): serialize db write-backs, stop error banner from shifting UI, surface save status
- ci: fix branch-build's Windows job too - same slash-in-name bug

## [1.0.33] - 2026-08-03

- fix(web): track sqlite3.wasm in git instead of a manual copy step
- ci: add a manual branch-build workflow, separate from the release pipeline

## [1.0.32] - 2026-08-02

- feat(dashboard): quick transaction entry, reordered nav, first-account onboarding
- Update roadmap with onboarding and UI changes
- docs: note a first-run setup assistant as a requested future item

## [1.0.31] - 2026-08-01

- fix(desktop): stop silently creating an empty database on a missing path

## [1.0.30] - 2026-08-01

- fix(web): stop rendering the PIN field as a real password input

## [1.0.29] - 2026-08-01

- fix(backup): use the same  folder name on desktop as web/Android

## [1.0.28] - 2026-08-01

- fix(web): stop the browser autofilling the PIN field with a saved password

## [1.0.27] - 2026-08-01

- fix(android): stop reading/writing a disconnected private-cache copy of the .mmb
- feat(budget): fix/défixer scenarios, real+virtual subcategories, closed-month averages
- Update roadmap with new budget and export suggestions

## [1.0.26] - 2026-07-31

- docs(roadmap): actually log the scenario simulator (missed in the last commit)
- docs: note a pending simulator tweak, log this session's changes
- feat(budget): add named what if scenario simulator
- fix(desktop): correct SQL comment-stripping that silently broke create new database

## [1.0.25] - 2026-07-31

- docs(roadmap): list outstanding requests before the changelog, log this session's work
- fix(transactions): stop capping the ledger at ~300 rows, browse by month instead
- fix(diagnostics): stop flagging normal transactions as duplicates or bad transfers
- feat(security): lock the PIN after repeated failures, store settings next to the database

## [1.0.24] - 2026-07-30

- fix(recurring): sort the recurring operations list chronologically

## [1.0.23] - 2026-07-30

- fix(analyzer): make the category spend analyzer responsive on narrow screens

## [1.0.22] - 2026-07-30

- fix(android): sign release APKs with a stable key instead of the debug key

## [1.0.21] - 2026-07-30

- fix(installer): install per-user, not per-machine
- feat(desktop): add Windows platform, installer, portable build, and encrypted portable prefs

## [1.0.20] - 2026-07-30

- feat(desktop): add Windows platform, installer, portable build, and encrypted portable prefs

## [1.0.19] - 2026-07-30

- feat(budget): add category spend analyzer for reliable budget adjustments
- docs(deploy skill): the work PC has no NAS access, skip the web mirror step there
- docs(claude.md): note the specific debug-mode bug and release-build timing
- docs(claude.md): add explicit port-free verification step to the dev loop
- docs(claude.md): spell out the edit-sheet UI pattern in full
- docs(claude.md): fold in dev-server gotchas from the other machine's session

## [1.0.18] - 2026-07-29

- feat(diagnostics): add read-only database integrity report

## [1.0.17] - 2026-07-29

- feat(budget): redesign as ranked bar chart, rename/delete envelopes, add transaction tooltips
- docs: add CLAUDE.md with project conventions and gotchas

## [1.0.16] - 2026-07-28

- feat(transactions,recurring): inline amount edit, recurring badge with occurrence count, quick recurring creation from ledger

## [1.0.15] - 2026-07-28

- fix(persistence): save/delete on transactions & recurring bills never wrote back to disk

## [1.0.14] - 2026-07-28

- feat(transactions): auto-confirm date picker, reconciled checkbox, account preselect; fix French accents app-wide

## [1.0.13] - 2026-07-28

- feat(budget): rebuild budget as per-account envelopes with auto-suggestions

## [1.0.12] - 2026-07-28

- feat(categories): category management screen, transaction search, fix auto-execute mapping

## [1.0.11] - 2026-07-27

- ci: skip build/release pipeline for doc-only commits
- fix(layout): dashboard crash on unbounded height, ledger row overflow

## [1.0.10] - 2026-07-27

- fix(layout): dashboard crash on unbounded height, ledger row overflow

## [1.0.9] - 2026-07-27

- Modif roadmap

## [1.0.8] - 2026-07-27

- roadmap: mark theme and forecast tabular-view items as done
- fix(theme): stop hardcoding white row backgrounds in ledgers
- feat(theme): selectable colour palettes and forceable light/dark mode
- feat(forecast): add tabular view toggle for the balance forecast

## [1.0.7] - 2026-07-27

- roadmap: mark recurring-transaction and forecast items as done
- feat(forecast): future-only balance chart with purchase simulation and configurable forecast-day balance
- feat(l10n): add French localization for Material widgets (date picker)
- feat(recurring): implement missing periodicities, fix catch-up overshoot, add pause toggle

## [1.0.6] - 2026-07-26

- ci: replace fragile rebase-retry with reset-and-redo on push conflict

## [1.0.5] - 2026-07-26

- roadmap: flag missing recurrence periods as top priority

## [1.0.4] - 2026-07-26

- ci: retry push with rebase on non-fast-forward (avoid race with manual pushes)

## [1.0.3] - 2026-07-26

- ci: fix duplicated intro paragraph in generated CHANGELOG entries
- Add ROADMAP.md with post-1.0 ideas

## [1.0.2] - 2026-07-26

- ci: add workflow_dispatch trigger for manual testing
- Add CI pipeline: analyze, test, build, auto-version, changelog, release

## [1.0.1] - 2026-07-26

### Corrigé
- Les feuilles d'édition (transaction, opération récurrente) ne tenaient
  compte que du clavier pour leur marge basse, pas de la barre de
  navigation système Android - les boutons "Enregistrer"/"Supprimer"
  pouvaient se retrouver à moitié masqués.

## [1.0.0] - 2026-07-25

Première version : lecture/écriture directe d'une base
[MoneyManager Ex](https://moneymanagerex.org/) (`.mmb`, SQLite standard),
en Flutter web + Android.

### Ajouté
- Tableau de bord (style bento) : solde par compte, graphique de prévision
  de solde (glisser pour explorer passé/futur, projection future basée sur
  les transactions récurrentes planifiées), dépenses par catégorie du mois,
  transactions récentes.
- Grand livre des transactions façon MMEX (colonnes Date/Tiers/Statut/
  Catégorie/Débit/Crédit/Solde/Remarques), avec solde courant par ligne,
  édition rapide de la date, pointage, et bascule automatique vers une vue
  en cartes sur petit écran.
- Opérations récurrentes : création/édition (y compris virements), durée
  limitée en nombre d'occurrences, remarque, rattrapage automatique des
  échéances passées à l'ouverture (silencieux ou avec confirmation),
  recherche plein texte et filtre par compte.
- Gestion des comptes : affichage/masquage, réordonnancement par
  glisser-déposer sur le tableau de bord.
- Suivi de budget par catégorie.
- Verrouillage par code PIN (hash salé, jamais stocké en clair),
  ré-activé automatiquement en arrière-plan sur mobile.
- Sauvegardes automatiques horodatées à chaque ouverture de la base
  (dossier `backups/` en natif, dossier `backup/` dans un répertoire
  autorisé par l'utilisateur sur le web).
- Web : lien direct et persistant vers le fichier `.mmb` (File System
  Access API, Chrome/Edge) permettant une écriture immédiate sur disque,
  comme en natif ; repli sur un export manuel pour les autres navigateurs.
- Design responsive (mobile/tablette/desktop) sur l'ensemble des écrans.
