# Roadmap

Idées et pistes pour la suite, non planifiées ni engagées - une liste de
courses, pas des engagements.

## Suggestions (à valider avant de s'y lancer)

- **Simulation long terme (retraite & scénarios sur les opérations
  récurrentes)** - pouvoir ajuster de nombreux paramètres (désactiver/
  modifier une opération récurrente réelle, en ajouter une virtuelle,
  un événement ponctuel) et projeter le solde sur plusieurs années,
  calcul 100% déterministe (jamais via l'IA, fiabilité explicitement
  demandée par l'utilisateur, 2026-09-02). En phase de planification -
  voir `PLAN_SIMULATION_LONG_TERME.md` pour le détail (ce qui existe déjà
  et sera réutilisé, questions ouvertes, découpage proposé en plusieurs
  sessions) avant de lancer le développement.
- **Rappels/notifications** pour les opérations récurrentes à venir
  (notification Android le jour J plutôt que seulement à l'ouverture de
  l'app).
- **Déverrouillage biométrique** (empreinte/visage) en plus ou à la place
  du code PIN, sur Android - `local_auth` package, s'intègre proprement à
  côté du `PinLockProvider` existant.
- Ne pas mettre toutes les fonctionnalité dans l'application Andoid, certaines ne sont pas nécessaire (budget, dépnses par catégorie ?...)
- Export csv des différents budgets
- **"1 mois" dans le sélecteur de période du simulateur de budget**
  (écran Budget, mode "Simulation") - n'offre actuellement que 3/6/12
  mois ; ajouter "1 mois", ordonné *avant* "3 mois".

## Priorité basse

- **Flutter figé à 3.44.8 sur GitHub** (workflows `release.yml` et
  `branch-build.yml`, 2026-12-03) - la dernière version stable (3.50)
  déclare `package:flutter/material.dart` obsolète (à remplacer par
  `package:material_ui/material_ui.dart`), ce que `flutter analyze` signale
  sur une quarantaine de fichiers et qui fait échouer toute la chaîne de
  publication. Épinglé sur la version utilisée en local (celle avec laquelle
  tout est vérifié) en attendant une vraie migration des écrans. À faire
  avant de monter la version de Flutter, en local comme sur GitHub.

- **Localisation multilingue.** Toute l'interface est actuellement en
  français en dur dans le code (pas de fichiers `.arb`/`intl_*`).
  `flutter_localizations` a bien été ajouté depuis, mais uniquement pour
  forcer les widgets Material génériques (le calendrier de `showDatePicker`
  notamment, qui s'affichait en anglais) en français via `locale: Locale('fr')`
  - ça ne couvre pas le texte de l'appli elle-même. Passage en `l10n`
    standard Flutter à prévoir si l'app doit un jour servir à quelqu'un
    d'autre que son utilisateur actuel - gros travail mécanique (extraire
    toutes les chaînes) plutôt que complexe, mais pas prioritaire tant
    qu'il n'y a qu'un seul utilisateur francophone.
- **Synchronisation via Google Drive ou Dropbox**, en plus du WebDAV
  actuel (Nextcloud). Pas juste un changement de config : `WebDavConfig`
  construit son URL en dur sur la structure spécifique de Nextcloud
  (`/remote.php/dav/files/<utilisateur>/...`, voir `webdav_client.dart`),
  et ni Drive ni Dropbox ne parlent WebDAV nativement de toute façon
  (Dropbox l'a retiré il y a des années, Drive ne l'a jamais eu) - il
  faudrait un vrai backend de sync séparé sur leurs API propres, pas une
  extension du client WebDAV existant. Noté 2026-09-03 suite à une
  question de l'utilisateur, pour ne pas l'oublier si le besoin se
  présente un jour - pas de demande concrète pour l'instant.

## Récemment fait

- ~~Le message "Opération supprimée - Annuler" ne disparaissait jamais~~ -
  **corrigé (2026-12-03)**. Flutter garde à l'écran un message qui porte un
  bouton d'action (`SnackBar.persist` vaut alors `true` par défaut) tant
  qu'on ne l'a pas fermé, quelle que soit sa durée. Il reste maintenant
  30 secondes puis disparaît (`showUndoSnackBar`,
  `lib/widgets/undo_snack_bar.dart`) ; une deuxième suppression remplace le
  message tout de suite au lieu d'attendre derrière le premier.

- ~~La synchro WebDAV du téléphone pouvait écraser la bonne base du
  serveur~~ - **corrigé (2026-12-01)**, après une vraie perte de données
  (deux fois dans la journée ; base restaurée depuis une copie). Une base de
  téléphone arrêtée depuis six semaines (mot de passe refusé après
  l'activation de la double authentification, sans aucun avertissement) avait
  reçu à l'ouverture les opérations récurrentes en retard, comptait donc
  comme "modifiée", et le conflit était départagé par la date des fichiers :
  Nextcloud garde la date de dernière modification du PC, plus ancienne, et
  le téléphone gagnait. Désormais :
  - aucune date ne départage plus rien ; en cas de conflit l'appli demande,
    en montrant pour chaque version le nombre d'opérations, la dernière
    saisie à la main et ce qui manque à l'autre ("Plus tard" ne change rien) ;
  - aucune opération récurrente n'est enregistrée tant que la copie du
    téléphone n'est pas confirmée à jour ; un bandeau signale une synchro en
    échec ;
  - un envoi ne peut écraser que la version que le téléphone connaît
    (`If-Match`) ; un fichier absent du serveur n'est (re)créé qu'après un
    "oui" ; un dossier fraîchement choisi n'est jamais envoyé d'office ;
  - une version reçue n'est considérée comme telle qu'une fois réellement
    enregistrée sur le téléphone (et lisible), et la version remplacée est
    toujours mise de côté dans "backup".

  Couvert par `test/webdav_database_provider_test.dart`, qui rejoue le
  scénario. **Ne pas réintroduire de résolution automatique des conflits.**

- ~~Impossible de sélectionner un tiers/une catégorie dans la liste quand
  un seul choix reste affiché~~ - **corrigé avec réserve (2026-08-24)**.
  Signalé d'abord sur le champ Tiers ("un seul tiers dans la liste, pas
  moyen de le sélectionner"), confirmé ensuite aussi sur Catégorie
  (capture d'écran : "boula" -> "Nourriture:Boulangerie" impossible à
  toucher), sur la page Transactions, **de façon intermittente/aléatoire**
  ("j'ai retesté plusieurs fois et maintenant ça marche") - jamais
  reproduit sur le tableau de bord ni sur les opérations récurrentes.
  Cause probable, confirmée par un test automatisé qui reproduit le
  symptôme (`test/widgets/searchable_select_field_test.dart`) : la ligne
  d'option, affichée dans une `ListView` à l'intérieur d'une infobulle
  superposée (`Autocomplete`), partage son arène de gestes avec le
  défilement de cette liste - or ce formulaire observe `DatabaseProvider`
  (`context.watch`), qui se redéclenche pour des raisons sans rapport
  (une sauvegarde différée qui se termine, etc.) ; si ça arrive pile entre
  l'appui et le relâchement du doigt/clic, Flutter reconstruit la ligne
  en plein milieu du geste et l'appui est silencieusement perdu - jamais
  reproduit sur le tableau de bord/les opérations récurrentes faute d'un
  formulaire aussi souvent reconstruit par autre chose que la saisie
  elle-même. Corrigé dans `lib/widgets/searchable_select_field.dart` en
  faisant sélectionner l'option par un `Listener.onPointerDown` brut
  (qui court-circuite entièrement cette arène de gestes) plutôt que par
  le `onTap` habituel d'un `ListTile`/`InkWell`. **Réserve du 2026-08-24**
  : cause réelle et corrigée dans un test qui la reproduit fidèlement
  (down → reconstruction externe → up, échouait avant, passe maintenant),
  mais jamais reproduite dans l'appli réelle elle-même (juste rapportée
  comme aléatoire par l'utilisateur) - à surveiller si ça revient malgré
  tout.

- ~~IA locale : mode IA sur la version web~~ - **fait (2026-08-22)**.
  Le mode IA (question-réponse en langage naturel) ne fonctionnait que
  sur desktop/Android, qui embarquent leur propre moteur llama.cpp. La
  version web ne peut pas exécuter de modèle dans le navigateur : le
  navigateur ne fait que parler HTTP à un **serveur llama.cpp que
  l'utilisateur fait tourner lui-même sur son PC** (`llama-server.exe
  -m mon_modele.gguf --host 0.0.0.0 --port 8792` - le port 8792 par
  défaut ne conflictue pas avec le serveur de dev 8791).
  Implémentation : `lib/services/nl_query/local_llm/local_llm_manager_web.dart`
  (nouveau) - implémentation web complète : activation, hôte/port du
  serveur (stockés dans `AppPreferences`, préférences par appareil - le
  serveur tourne sur la machine de l'utilisateur, pas dans la base),
  extraction d'intention et questions libres via HTTP vers le serveur,
  et **accès complet aux données** qui exécute le plan SQL directement
  sur le `MmexRepository` en mémoire (la version web n'a pas de chemin
  de fichier - la sécurité repose sur la validation SELECT-only de
  `sql_query_engine.dart`, pas sur une ouverture en lecture seule).
  `local_llm_support.dart` passe de binaire (io/stub) à ternaire
  (io/web/stub). `local_llm_settings_card.dart` gagne une variante web
  plus légère (pas de téléchargement de modèle ni de réglages GPU - le
  modèle est géré par le serveur externe) avec un bouton
  "Tester la connexion" qui ping `/health` du serveur.
  `nl_query_dialog.dart` passe `repo:` plutôt que `dbPath:` en mode web.
  ~12 nouveaux tests (`local_llm_manager_web_test.dart`, serveur HTTP
  factice sur port aléatoire).
- ~~IA locale : durcissement post-revue du mode "accès complet aux
  données"~~ - **fait (2026-08-22)**. Revue de code du travail ci-dessous,
  six durcissements (`lib/services/nl_query/local_llm/sql_query_engine.dart`
  et `lib/widgets/nl_query_dialog.dart`) : (1) **réponse rendue en
  Markdown** - le mode rapport demande des sections/titres/puces, ce qui
  était illisible en bloc de texte brut : les réponses IA (libre et
  SQL-grounded) passent par `MarkdownBody` (paquet `flutter_markdown`),
  les réponses calculées et erreurs restent du `Text` simple ;
  (2) **plafond de 4 étapes par plan SQL** (`extractValidatedSqlPlan`
  rejette au-delà, échec fermé) - chaque étape est une requête séquentielle,
  un plan sans borne aurait pu faire tourner le dialogue indéfiniment ;
  (3) **plafond de 150 tiers dans le vocabulaire injecté** - une base avec
  des centaines de tiers gonflait le prompt (et chaque requête HTTP) d'une
  ligne quasi inutile, triée et tronquée avec un marqueur "... (N autres)" ;
  (4) **troncature sur frontière de ligne** - la troncature par budget de
  60 000 caractères retire des lignes entières de la fin (recherche
  binaire) au lieu de couper le JSON en plein caractère : le modèle reçoit
  toujours du JSON valide ; (5) **flag de troncature calculé une seule fois**
  (avant troncature, réutilisé pour le flag global ET le flag par étape) et
  **utilisé par étape** - l'étape de réponse dit maintenant *quel* résultat
  précis est partiel, en plus du paragraphe ATTENTION global ;
  (6) **exemple SQL cassé retiré du prompt par défaut** - un fragment
  `SELECT strftime(...), (SELECT categoryFullPath FROM ...) ...` mélangeait
  un nom de helper Dart et des `...` non exécutables que le modèle pouvait
  imiter ; seule la version complète et correcte reste. ~6 nouveaux tests
  (`sql_query_engine_test.dart`).
- ~~IA locale : vraies réponses d'analyse (rapports, pas juste un
  chiffre)~~ - **fait (2026-08-22)**. Suite directe de la correction
  ci-dessous : le mode "accès complet aux données" (desktop) savait
  répondre à un "combien ?" mais pas à une vraie question d'analyse
  ("analyse mes dépenses liées aux vacances sur les 3 derniers mois") -
  une seule requête SQL, 500 lignes max jetées dans le prompt, et une
  consigne de réponse "en 1-2 phrases" qui écrasait tout le reste.
  Quatre améliorations (`lib/services/nl_query/local_llm/`) :
  (1) **plan SQL multi-étapes** - le modèle peut maintenant répondre
  `{"steps": [{"objectif": "...", "sql": "SELECT ..."}, ...]}` (1 à N
  requêtes, exécutées l'une après l'autre sur la même connexion en
  lecture seule, chaque résultat étiqueté par son "objectif" et passé à
  l'étape de réponse) ; `extractValidatedSqlPlan` valide chaque étape
  avec exactement les mêmes règles SELECT-only que
  `extractValidatedSql` (un plan invalide échoue fermé, jamais
  partiellement exécuté) ;
  (2) **vocabulaire réel injecté dans le prompt** - à chaque question,
  les noms réels des comptes, catégories (chemin complet
  "Parent:Enfant") et tiers de la base ouverte sont ajoutés en bas du
  prompt SQL (`buildEffectiveSqlSystemPrompt`, fonction pure calculée à
  la volée, jamais persistée - le bouton "Réinitialiser" de Paramètres
  restaure toujours exactement le prompt par défaut) ; le prompt par
  défaut documente ces deux points et dit au modèle d'utiliser
  EXACTEMENT ces noms ;
  (3) **budget de taille au lieu du plafond de 500 lignes** - les
  résultats sont encodés en JSON avec un budget total d'environ
  60 000 caractères ; au-delà, la troncature est annoncée explicitement
  au modèle ("tes données sont donc partielles, dis-le clairement")
  plutôt que de tronquer silencieusement ; le prompt SQL enjoint de
  préférence d'AGRÉGER en SQL (GROUP BY année/catégorie, top N) plutôt
  que de renvoyer des milliers de lignes brutes ;
  (4) **réponse adaptative** - la consigne de la seconde passe de
  génération dépend de la question : question simple → une ou deux
  phrases ; question d'analyse/rapport/bilan/répartition → rapport
  structuré (sections avec titres et puces, détail par catégorie et par
  année/mois, plus gros postes mis en évidence, total général, 2
  décimales et €), `n_predict` de cette passe passe de 400 à 2048
  tokens pour laisser la place à un vrai rapport. Sécurité inchangée :
  même connexion `OpenMode.readOnly`, même validation SELECT-only,
  même contrat "ne jette jamais d'exception" (null en cas d'échec à
  n'importe quelle étape). ~40 nouveaux tests
  (`sql_query_engine_test.dart`, `local_llm_manager_io_test.dart`,
  `llama_server_client_test.dart`).
- ~~Questions thématiques de l'IA locale ("mes dépenses liées aux
  vacances")~~ - **fait (2026-08-22)**. Le mode "accès complet aux données"
  (IA locale, desktop) savait écrire du SQL pour les questions nommant une
  catégorie, un compte ou un tiers - mais une question désignant un *thème*
  ("vacances", "courses", "carburant") n'avait aucun moyen de l'exprimer :
  ni le prompt par défaut ni le vocabulaire fermé de la première passe ne
  savaient y faire correspondre quoi que ce soit. Deux corrections
  (`lib/services/nl_query/local_llm/`) : (1) le prompt SQL par défaut
  (éditable dans Paramètres, bouton "Réinitialiser" inchangé) explique
  maintenant au modèle qu'un thème/mot-clé se cherche **uniquement dans les
  noms de catégorie** (`C.CATEGNAME LIKE '%mot%'`) - jamais dans
  `CHECKINGACCOUNT_V1.NOTES`, les notes libres étant trop vagues pour servir
  de base de recherche - et que, si aucun nom de catégorie ne correspond, il
  doit répondre `sql: null` plutôt que de deviner ; avec un exemple concret
  de requête de type "analyse" (total + répartition par catégorie et par
  mois via `substr(TRANSDATE, 1, 7)` et `date('now', '-3 months')`) ;
  (2) `n_predict` de l'appel de génération SQL passe de 768 à 1024 tokens -
  une requête avec JOINs + GROUP BY échappé dans du JSON dépassait
  facilement l'ancienne limite. 2 nouveaux tests
  (`sql_query_engine_test.dart`, `llama_server_client_test.dart`).
  Conséquence : une question thématique n'a de réponse que si une catégorie
  existe dont le nom contient le mot - "vacances" ne trouve rien si la
  catégorie s'appelle "Loisirs" (le modèle doit alors le dire clairement
  plutôt qu'inventer).
- ~~Maximiser la fenêtre au démarrage (desktop)~~ - **fait (2026-08-21)**.
  `windows/runner/win32_window.cpp`'s `Show()` : `SW_SHOWNORMAL` →
  `SW_SHOWMAXIMIZED`. La taille 1280x720 codée dans `main.cpp` reste la
  taille "restaurée" (visible via le bouton pour désagrandir), seul l'état
  initial change.
- ~~Bouton "Annuler la suppression" d'une transaction~~ - **fait
  (2026-08-21)**. Supprimer une opération affiche maintenant un SnackBar
  ("Opération supprimée.") avec une action "Annuler" - la recrée avec
  toutes ses valeurs d'origine (montant, date, compte, tiers, catégorie,
  notes, statut pointée/en pause, lien vers une récurrente si elle en
  provenait). Reste un filet de rattrapage immédiat, pas un historique :
  une fois le SnackBar disparu (ou une autre action effectuée), plus
  moyen de revenir en arrière autrement que par les sauvegardes
  automatiques - inchangé sur ce point. Nouvelle méthode
  `MmexRepository.restoreTransaction` (tout ce dont elle a besoin doit
  être capturé par l'appelant *avant* `deleteTransaction`, qui efface
  aussi les tables `APP_TRANSACTION_BILL_LINKS`/`APP_PAUSED_TRANSACTIONS`
  dont elle dépend) - un nouveau TRANSID est inévitable, MMEX n'offre
  aucun moyen de réutiliser celui d'une ligne supprimée. 3 nouveaux tests
  (`test/restore_transaction_test.dart`).
- ~~Tri/personnalisation des colonnes du grand livre~~ - **fait
  (2026-08-21)**. Nouveau bouton icône "Colonnes" dans la barre du haut
  de l'écran Transactions (vue tableau desktop/large écran uniquement -
  la vue "cartes" mobile n'est pas construite par colonnes) :
  - **Tri** : cliquer un en-tête (Date/Tiers/Statut/Catégorie/Débit-
    Crédit/Solde/Remarques) trie les lignes, un second clic inverse le
    sens (flèche affichée) - un pur réordonnancement d'affichage, ne
    recalcule jamais le Solde qui reste celui déjà calculé en ordre
    chronologique réel. Volontairement non persisté (contrairement à
    l'ordre/visibilité des colonnes ci-dessous) - repart de l'ordre
    naturel (date, plus récent en premier) à chaque nouvelle visite de
    l'écran.
  - **Masquer/afficher et réordonner** les colonnes via une feuille
    dédiée (case à cocher + poignée glisser-déposer), appliqué
    immédiatement, persisté dans le fichier de paramètres compagnon
    (`DatabaseProvider.ledgerColumnOrder`/`ledgerHiddenColumns`, même
    convention que `accountOrder`/`hiddenAccountIds`) - donc partagé
    entre tous les appareils ouvrant ce fichier. Toujours au moins une
    colonne visible (refus silencieux + SnackBar sinon). Débit/Crédit
    reste une seule unité personnalisable (masquer/déplacer l'un déplace
    l'autre), pas deux colonnes indépendantes.
- ~~Dupliquer une opération du grand livre~~ - **fait (2026-08-21)**.
  Bouton "Dupliquer" dans la fiche d'édition d'une transaction existante
  (à côté de "Supprimer"), pour repartir d'une opération similaire sans
  tout ressaisir. Ferme la fiche courante et en rouvre une nouvelle
  ("Nouvelle transaction") préremplie avec compte, tiers, catégorie, type
  (dépense/revenu/virement), compte destination si virement, et notes de
  l'opération source - **montant et date volontairement pas repris**
  (montant vide à saisir, date sur aujourd'hui), ainsi que "Pointée"/
  "En pause" qui repartent à leurs valeurs par défaut, une opération
  dupliquée n'étant pas encore pointée par la banque. Implémenté via un
  nouveau champ `TransactionEditorSheet.duplicateFrom` (même principe que
  `voicePrefill`) et un nouveau champ `duplicateFrom` sur
  `TransactionEditorResult`, géré par `openTransactionEditor`
  (`lib/widgets/transaction_entry_flow.dart`) qui se rappelle lui-même une
  fois la fiche fermée - même convention déjà utilisée pour la
  réaffectation de catégorie en masse et la synchro de montant vers une
  récurrente. `flutter analyze`/`flutter test` propres.
- ~~Délai de grâce avant redemander le code PIN (Android)~~ - **fait
  (2026-08-08)**. Auparavant, dès que l'appli passait en arrière-plan ne
  serait-ce qu'un instant, revenir dessus redemandait systématiquement le
  code PIN - trop pénible en usage réel. Un délai de grâce de 3 minutes
  (`PinLockProvider.backgroundGracePeriod`) est maintenant appliqué : le
  code n'est redemandé que si l'appli est restée en arrière-plan au moins
  3 minutes, et le délai repart de zéro à chaque retour au premier plan.
- ~~Conflit WebDAV résolu automatiquement par horodatage~~ - **fait
  (2026-08-08), puis supprimé (2026-12-01) : a causé une perte de données,
  voir "Récemment fait"**. Un conflit détecté à l'ouverture/synchro
  automatique
  (les deux côtés ont changé depuis la dernière synchro) demandait
  systématiquement un choix manuel, même quand un seul appareil avait
  réellement été utilisé - pénible en usage quotidien réel côté téléphone.
  Résolu automatiquement maintenant en comparant la date de dernière
  modification du fichier local (SAF) à l'en-tête HTTP `Last-Modified` du
  fichier distant, et en gardant la plus récente - le choix manuel
  (boîte de dialogue) ne reste nécessaire que si l'un des deux horodatages
  est indisponible ou illisible. Suppose que les horloges des deux
  appareils concordent à peu près - accepté explicitement par l'utilisateur.
- ~~Vérification de mise à jour avant le code PIN~~ - **fait (2026-08-07)**.
  Deux bugs de régression trouvés le jour même :
  1. La vérification ne se déclenchait plus du tout (ni desktop ni Android)
     car elle s'appuyait sur un Navigator qui n'existe qu'une fois
     déverrouillé - corrigé en la déclenchant depuis l'écran de sélection
     de base/PIN lui-même.
  2. Une fois ce premier bug corrigé, la boîte de dialogue de mise à jour
     apparaissait puis disparaissait aussitôt sur Android (jamais visible
     du tout sur desktop, encore plus rapide) : chaque changement d'écran
     du parcours de déverrouillage (sélection base → PIN → déverrouillé)
     recréait un tout nouveau conteneur de navigation, détruisant la boîte
     de dialogue au passage. Corrigé en remplaçant ça par un conteneur
     unique et stable qui survit à toute la session - la boîte de dialogue
     reste maintenant affichée quel que soit l'écran qui se prépare
     derrière, et étant modale, bloque l'interaction avec cet écran tant
     qu'elle n'est pas traitée.
- ~~Question en langage naturel "somme des opérations récurrentes" fausse~~
  - **fait (2026-08-07)**. Deux bugs distincts trouvés en testant "Donne moi
  la somme des opérations récurrentes sur le compte Boursorama" sur
  desktop : (1) le petit modèle local (Qwen2.5) recopiait parfois mal le
  nom du compte dans son propre JSON - la réponse portait sur "Crédit
  Agricole Compte commun" au lieu de "Boursorama" ; corrigé en résolvant
  compte/catégorie/tiers sur le texte réel de la question plutôt que sur le
  champ recopié par le modèle. (2) "opérations récurrentes" comptait les
  opérations déjà enregistrées dans le grand livre et liées à une
  récurrence, pas le calendrier des opérations récurrentes lui-même -
  changé pour répondre uniquement à partir du calendrier (BILLSDEPOSITS),
  comme la page "Opérations récurrentes" et le "Prévu" du tableau de bord.
- ~~Totaux (dépenses/revenus/différence) sur la page "Opérations
  récurrentes"~~ - **fait (2026-08-07)**, affichés uniquement quand un seul
  compte est sélectionné.
  Se déclenchait auparavant seulement une fois `HomeShell` affiché - donc
  après un déverrouillage complet. Déplacée dans `app.dart`'s `_PinGate`,
  dès que l'écran de choix de fichier/code PIN apparaît. Ajout d'une
  `navigatorKey` racine (`rootNavigatorKey`) pour que la boîte de dialogue
  puisse s'afficher correctement quel que soit l'écran affiché au moment
  où la vérification (un vrai appel réseau) se termine - un contexte pris
  sur un écran de connexion spécifique mourrait dès que cet écran change
  (choix du fichier → code PIN → appli réelle), perdant silencieusement la
  proposition si la vérification n'avait pas fini à temps.

  Découverte au passage, sans rapport : `flutter build windows` échoue
  actuellement (composant Windows manquant, `atlbase.h`, pour
  `flutter_local_notifications` - ajoutée plus tôt pour les notifications
  de synchro WebDAV). Pas corrigé - nécessite l'installation d'un
  composant Visual Studio, à faire manuellement si la version desktop doit
  être reconstruite prochainement.

  `flutter analyze`/`flutter test` (288)/`flutter build apk --release`/
  `flutter build web --release` tous vérifiés propres.

- ~~Saisie vocale : "Boursorama" gagnait le tiers alors que "Carrefour"
  était dit explicitement~~ - **fait (2026-08-07)**. Une fois le compte
  correctement reconnu (voir les deux entrées précédentes), un dernier
  souci restait : dire "chez Carrefour ... sur le compte Boursorama" -
  avec une banque nommée à la fois tiers (pour ses propres frais) et
  compte - laissait "Boursorama" (le nom le plus long) l'emporter aussi
  sur le tiers, `bestNameMatch` n'ayant aucune idée que ce mot venait déjà
  de servir à identifier le compte. Les mots du compte reconnu sont
  maintenant retirés du texte avant la recherche de tiers/catégorie, pour
  qu'un même mot ne puisse jamais gagner deux champs différents. Nouveau
  test reproduisant exactement le cas signalé.

  `flutter analyze`/`flutter test` (288)/`flutter build apk --release`
  tous vérifiés propres.

- ~~Reconnaissance du compte vocal : cause enfin trouvée~~ - **fait
  (2026-08-07)**. L'aperçu en direct ajouté dans l'entrée précédente a
  immédiatement montré "Compte : inchangé" malgré "compte" bien présent
  dans la phrase - donc pas un souci de reconnaissance vocale, un souci
  d'égalité dans le score mot par mot. Cause réelle : l'utilisateur a un
  compte masqué "Boursorama Perso Livret" qui partage le mot "Boursorama"
  avec le compte actif "Boursorama Perso" - les deux comptes ex-aequo, et
  l'algorithme refuse (à raison) de deviner en cas d'égalité. Les comptes
  masqués sont maintenant explicitement exclus de la liste passée à la
  saisie vocale (`repo.getAccounts().where((a) => !dbProvider.isAccountHidden(a.id))`),
  seuls les comptes réellement sélectionnables entrent en concurrence.

  Au passage (remarque pertinente de l'utilisateur, qui a fait le lien
  avec le bug de sauvegarde silencieuse de la veille) : le tableau de bord
  et l'onglet Transactions avaient chacun leur **propre copie complète**
  du code d'ouverture de fiche/saisie vocale - exactement la duplication
  qui avait déjà causé ce bug de sauvegarde silencieuse (une copie mise à
  jour, l'autre oubliée). Les deux copies sont maintenant fusionnées dans
  `lib/widgets/transaction_entry_flow.dart` (`openTransactionEditor`/
  `startVoiceEntry`), utilisé par les deux écrans - plus aucun risque que
  l'un dérive de l'autre à l'avenir.

  `flutter analyze`/`flutter test` (287)/`flutter build apk --release`/
  `flutter build web --release` tous vérifiés propres.

- ~~Reconnaissance du compte vocal : toujours en échec malgré deux
  correctifs~~ - **en cours de diagnostic (2026-08-07)**. Le mot par mot
  (voir entrée précédente) a été vérifié correct par deux tests distincts
  reproduisant exactement la phrase et les comptes réels de l'utilisateur
  ("35 euros sur le compte boursorama perso chez carrefour alimentation"
  → résout bien le bon compte, en isolation ET via `TransactionEditorSheet`
  au complet) - pourtant en conditions réelles sur le téléphone, la fiche
  s'ouvre toujours sur le compte par défaut. Cause encore non identifiée :
  soit le texte réellement transcrit diffère de ce que l'utilisateur croit
  avoir dit/vu, soit un écart entre le comportement testé et l'appareil
  réel. Ajouté en attendant : un aperçu visible dans l'écran de dictée
  ("Compris : ... / Compte reconnu : ...") montrant exactement ce que
  `parseVoiceTransaction` a compris, avant même d'ouvrir la fiche - sert
  à la fois de diagnostic (isole si le problème est dans l'analyse ou
  après) et de fonctionnalité utile en soi (repérer une mauvaise
  reconnaissance tout de suite plutôt qu'après coup).

  `flutter analyze`/`flutter test` (287)/`flutter build apk --release`
  tous vérifiés propres.

- ~~Reconnaissance vocale du compte : toujours en échec malgré le premier
  correctif~~ - **fait (2026-08-07)**. Cause réelle : le premier correctif
  (voir entrée précédente) exigeait une correspondance exacte du nom
  complet du compte - mais les vrais comptes de l'utilisateur sont
  composés de plusieurs mots ("Boursorama Perso", "Crédit Agricole
  Compte Commun"), que personne ne prononce en entier à l'oral.
  Remplacé par une correspondance mot par mot : le compte dont le plus
  de mots significatifs (hors "compte" et les articles/possessifs)
  apparaissent dans la phrase l'emporte - et en cas d'égalité entre deux
  comptes (ex. "compte crédit agricole" tout seul, avec un compte
  "...Compte Commun" et un "...Codevi" existants) reste `null` plutôt
  que de deviner au hasard. 2 nouveaux tests pour ce cas d'égalité.

- ~~Bannière de conflit WebDAV : aucun retour visible après avoir tapé
  "Résoudre"~~ - **fait (2026-08-07)**. La vérification télécharge
  réellement la version distante pour comparer - un vrai temps réseau,
  sans rien à l'écran pour l'indiquer. Un spinner plein écran bloque
  maintenant l'interface le temps de cette vérification, jusqu'à ce que
  la boîte de dialogue de choix apparaisse ou que la résolution
  silencieuse (versions identiques) se termine.

  `flutter analyze`/`flutter test` (287)/`flutter build apk --release`
  tous vérifiés propres.

- ~~Android : "je ne peux pas valider" en saisissant une transaction, +
  reconnaissance du compte à la voix~~ - **fait (2026-08-06)**. Trois
  bugs distincts trouvés en testant en direct avec l'utilisateur :
  1. La fiche transaction restait techniquement tapable pendant sa courte
     animation de fermeture - quelques taps impatients sur "Enregistrer"
     avant qu'elle disparaisse vraiment enregistraient chacun une nouvelle
     transaction (aucun identifiant à mettre à jour pour une nouvelle
     opération, donc chaque appel est un insert). Un verrou `_saving`
     désactive le bouton dès le premier tap.
  2. Plus sérieux : `dashboard_screen.dart` avait sa propre copie de la
     logique d'ouverture de fiche, restée sur `showModalBottomSheet<CategoryChange?>`
     - jamais mise à jour quand `TransactionEditorSheet._save` a commencé
     à retourner un type différent (`TransactionEditorResult`, ajouté avec
     la synchro de montant vers les récurrentes). Aucune erreur à la
     compilation (`Navigator.pop`/`showModalBottomSheet` ne sont reliés
     qu'à l'exécution) : une erreur de cast silencieuse à chaque fermeture,
     qui empêchait `dbProvider.touch()` de s'exécuter - la transaction
     s'enregistrait bien en mémoire (d'où "elle est bien là" à l'écran)
     mais n'atteignait jamais le vrai fichier .mmb. Seulement si le "+" du
     tableau de bord était utilisé (celui de l'onglet Transactions,
     insensible à ce bug, a sa propre copie déjà correcte).
  3. La saisie vocale ne reconnaissait jamais un compte du tout - dire
     "sur le compte Boursorama" ne changeait rien au compte, "Boursorama"
     atterrissait dans Tiers (ou Catégorie) à la place, faute de mieux.
     `parseVoiceTransaction` accepte maintenant la liste des comptes et
     tente une correspondance - uniquement si le mot "compte" est
     prononcé quelque part, pour ne jamais confondre un compte avec un
     tiers du même nom au hasard (exactement ce qui arrivait avant).

  4 nouveaux tests de reconnaissance de compte
  (`test/voice_entry/voice_transaction_parser_test.dart`).
  `flutter analyze`/`flutter test` (285)/`flutter build apk --release`/
  `flutter build web --release` tous vérifiés propres.

- ~~Pause d'une opération du grand livre + synchro montant vers l'opération
  récurrente liée~~ - **fait (2026-08-06)**. Deux demandes distinctes :
  1. Case "En pause" dans la fiche d'une transaction existante - contrairement
     à la pause d'une opération récurrente (qui n'affecte que l'ajout auto/le
     prévisionnel), ici la transaction est réellement exclue du solde et des
     rapports. Réutilise le statut natif "Void" ('V') de MMEX plutôt qu'un
     nouveau filtre applicatif : déjà exclu de *toutes* les requêtes de solde
     de `mmex_repository.dart` (`accountBalance`, `dailyNetTotals`, etc.) sans
     rien y toucher, et compris nativement par le vrai MMEX desktop si le
     fichier y est un jour rouvert. Void partage son unique champ STATUS avec
     "Pointée" (Reconciled) - `APP_PAUSED_TRANSACTIONS` retient si elle était
     pointée juste avant la pause, pour le restaurer correctement à la
     dépause plutôt que de le perdre silencieusement. Ligne grisée (opacité
     55%, même valeur que la pause des opérations récurrentes) + badge dans
     le grand livre (tableau et cartes) ; colonne Statut affiche "V".
  2. Modifier le montant d'une opération provenant d'une récurrente
     (`APP_TRANSACTION_BILL_LINKS`, déjà utilisé pour le badge "généré par
     une récurrente") propose maintenant - **toujours avec confirmation,
     jamais silencieux** - de répercuter le nouveau montant sur le modèle
     récurrent pour les prochaines échéances (`lib/widgets/bill_amount_sync.dart`,
     même schéma que la proposition existante de réaffectation en masse
     d'une catégorie).

  5 nouveaux tests (`test/transaction_pause_test.dart`) : exclusion/retour
  au solde, "Pointée" qui survit à un aller-retour pause/dépause, nettoyage
  du marqueur de pause à la suppression, résolution du lien vers la
  récurrente. `flutter analyze`/`flutter test` (280) propres.

- ~~Champ "Payé" renommé en "Tiers" + saisie vocale dédiée~~ - **fait
  (2026-08-06)**. Ce que le signalement initial ("le 'Payé' n'est pas
  bien pris en compte" en saisie vocale) désignait en fait : le champ
  payee de la fiche transaction/opération récurrente s'appelait "Payé"
  au lieu du terme MoneyManager Ex standard "Tiers" - déjà utilisé
  ailleurs dans le code (`database_diagnostics.dart`). Renommé partout
  (libellé du champ dans `transactions_screen.dart`/`recurring_screen.dart`,
  et le texte de repli "Payé inconnu" -> "Tiers inconnu" dans les 9
  fichiers qui l'affichent). `SearchableSelectField` (le widget partagé
  derrière Tiers *et* Catégorie) gagne un bouton micro optionnel
  (`enableVoiceInput`, Android uniquement) qui dicte directement dans le
  texte de recherche - réutilise le chemin de filtrage existant (donc
  toujours un choix dans la liste filtrée à confirmer, jamais une
  sélection automatique sur la seule foi de la reconnaissance vocale),
  activé pour l'instant seulement sur Tiers dans les deux formulaires
  (pas Catégorie, pas demandé). `flutter analyze`/`flutter test` (275)/
  `flutter build web --release`/`flutter build apk --release` tous
  vérifiés propres.

- ~~Graphique de prévision de solde : le passé n'était plus visible~~ -
  **fait (2026-08-06)**. Régression réelle, confirmée par l'historique
  Git : la toute première version de ce graphique (`c2f44ca`, avant
  l'ajout de la simulation d'achat) était pannable dans le passé (échelle
  jour/semaine/mois, `historyPadding`) ; remplacée depuis par un
  graphique "futur uniquement" qui n'a jamais retrouvé cette capacité.
  `ForecastChart._buildPoints` construit maintenant aussi un segment
  d'historique **réel** (jamais projeté) avant aujourd'hui, sur la même
  durée que celle déjà sélectionnée dans "Durée affichée" (symétrique :
  "1 mois" = 1 mois avant + 1 mois après) - `MmexRepository.dailyNetTotals`
  (l'équivalent réel de `recurringDailyNet`, déjà utilisé pour le futur)
  bucketé par jour en une seule requête, plus `accountBalance(asOf:)` pour
  amorcer le cumul, jamais une requête par jour. L'historique s'affiche en
  trait plein, la projection reste en pointillés (la distinction existait
  déjà via `_Point.projected`, aucun nouveau code de rendu nécessaire).
  Piège évité au passage : la date de départ des mensualités de l'achat
  simulé était calculée à partir de `points.first.day`, qui devient
  maintenant le début de l'historique au lieu d'aujourd'hui - désormais
  ancrée explicitement sur `today`. `flutter analyze`/`flutter test`
  (275) propres.

- ~~État des lieux : mots clé de la saisie vocale (revenu, "Payé")~~ -
  **fait (2026-08-06)**. Liste de mots clé déclenchant un revenu
  (`_incomeKeywords`, `voice_transaction_parser.dart`) : seulement
  "reçu", "salaire", "remboursement", "encaissé", "prime" - "revenu"
  lui-même en était absent, correspondance exacte avec le signalement
  utilisateur. Ajouté (sans ambiguïté possible). "Payé" volontairement
  **pas** ajouté : plus courant au quotidien pour désigner une *dépense*
  ("payé mon loyer", "payé les courses") que pour "j'ai été payé" -
  l'ajouter sans discernement aurait échangé le défaut actuel (mot non
  reconnu, une correction d'un tap) contre un risque pire (dépense
  classée revenu par erreur, silencieusement) ; question renvoyée à
  l'utilisateur plutôt que tranchée à sa place.

- ~~Synchronisation WebDAV intégrée (Android)~~ - **fait, vérifié en
  conditions réelles par l'utilisateur (2026-08-04)** - a trouvé deux
  vrais manques, corrigés le jour même, voir l'entrée "Suite de la
  synchronisation WebDAV" plus bas. Remplace
  Autosync (app tierce payante, qui créait des conflits inexpliqués - dont
  un sur la base elle-même juste avant ce chantier, désactivée par
  l'utilisateur au passage). Nouvelle section `lib/services/webdav/` :
  client HTTP minimal (`webdav_client.dart` - HEAD/GET/PUT contre l'URL
  Nextcloud standard, auth HTTP Basic avec mot de passe d'application, pas
  de PROPFIND/XML) ; logique de décision pure et testée exhaustivement
  (`webdav_sync_decision.dart` - un conflit n'est signalé QUE si le
  téléphone ET le serveur ont changé depuis la dernière synchro connue,
  jamais par simple comparaison d'horodatage) ; identifiants + repère de
  synchro stockés chiffrés et 100% locaux au téléphone
  (`webdav_sync_store.dart`, réutilise `EncryptedFilePreferences` - même
  mécanisme que le hash du code PIN, nouveau fichier dans le dossier de
  support de l'appli, jamais dans le dossier SAF synchronisé) ;
  orchestration (`webdav_sync_service.dart`). `DatabaseProvider` reste le
  seul point d'entrée (comme pour `AndroidFileLink`/`MmexDatabase`
  ailleurs dans ce fichier) : réconciliation automatique et silencieuse au
  lancement (sauf conflit détecté, jamais résolu à l'aveugle), bouton
  "Synchroniser maintenant" dans Paramètres, icône dans le tableau de bord,
  bannière de conflit dans l'appli. La version non choisie lors d'un
  conflit est toujours sauvegardée dans le dossier "backup" existant avant
  d'être écrasée.

  Découverte importante en cours de route : le manifeste Android de
  production n'avait **aucune permission INTERNET** déclarée - elle
  n'avait jamais manqué car tous les appels réseau précédents étaient
  Windows uniquement, mais la vérification de mise à jour Android
  (livrée plus tôt le même jour) faisait déjà de vrais appels HTTP.
  Corrigée au passage - les deux fonctionnalités en dépendaient.

  `flutter analyze`/`flutter test` (223 tests, dont 55 nouveaux pour cette
  fonctionnalité - logique de décision, client HTTP via `MockClient`,
  stockage chiffré, orchestration complète avec un faux serveur)/
  `flutter build apk --release`/`flutter build web --release` tous
  vérifiés propres. Reste à vérifier en conditions réelles sur le vrai
  serveur Nextcloud de l'utilisateur : présence effective d'un en-tête
  ETag, comportement de la toute première synchro contre les vraies
  données, et un vrai scénario de conflit de bout en bout.

- ~~Suite de la synchronisation WebDAV : 3 manques trouvés en conditions
  réelles~~ - **fait (2026-08-04)**. La toute première synchro réelle de
  l'utilisateur a immédiatement révélé ce que la conception n'avait pas
  anticipé :
  1. **"J'ai tapé Résoudre, rien ne s'est affiché"** - en fait le
     comportement prévu (les deux copies se sont révélées identiques une
     fois vraiment comparées, rien à choisir - cas plausible juste après
     avoir désactivé Autosync), mais totalement silencieux : aucun signe
     que quoi que ce soit s'était passé. `handleWebDavSyncTap`
     (`webdav_conflict_dialog.dart`) affiche maintenant un SnackBar dans
     les deux cas (résolution silencieuse vs vrai échec), et un autre
     après une vraie résolution de conflit confirmant la version gardée.
  2. **Un vrai bug** : une modification faite sur desktop restait
     invisible sur Android tant que l'appli n'était pas relancée à froid -
     `restoreLastDatabase()` (seul point d'entrée de la réconciliation
     WebDAV) ne s'exécute qu'une fois par processus, au tout premier
     lancement. Or sur Android, "rouvrir l'appli" veut presque toujours
     dire "revenir depuis le multitâche" (l'OS garde le processus vivant),
     pas un vrai redémarrage - ce cas ne redéclenchait donc jamais la
     vérification. Corrigé en réconciliant aussi sur
     `AppLifecycleState.resumed` (`app.dart`), via le `syncNow()` déjà
     existant du bouton manuel (gère déjà correctement le cas "base
     ouverte en direct").
  3. Demande de l'utilisateur au passage : pousser aussi automatiquement
     les modifications faites sur Android **en quittant** l'appli
     (`AppLifecycleState.paused`), pas seulement au prochain lancement -
     symétrique du point 2. Comme personne ne regarde l'écran à ce
     moment-là, la bannière in-app ne suffit pas : ajout d'une vraie
     notification Android locale (`flutter_local_notifications`, nouvelle
     dépendance - nécessite `POST_NOTIFICATIONS` au manifeste et
     `coreLibraryDesugaringEnabled` côté Gradle, sinon le build release
     échoue à `checkReleaseAarMetadata`) confirmant l'envoi. Best-effort
     assumé : Android peut suspendre le processus peu après `paused`, donc
     un envoi lent n'est pas garanti d'aboutir - net progrès sur "il fallait
     y penser", pas une garantie absolue.

  Les deux déclencheurs automatiques réutilisent `syncNow()` tel quel (déjà
  bidirectionnel : pousse ou tire selon ce qui a réellement changé), donc
  aucune nouvelle logique de décision - seulement de nouveaux points
  d'appel. `flutter analyze`/`flutter test` (223)/`flutter build web
  --release`/`flutter build apk --release` tous vérifiés propres.

- ~~Régression critique : plus aucune base ne s'ouvrait, sur les 3
  plateformes~~ - **fait, confirmé résolu en direct par l'utilisateur
  (2026-08-04)**. Introduite par le correctif du même jour "PIN gate
  substitute screens Navigator/Overlay" (voir plus bas) : `_gated()`
  construisait un nouveau `Navigator` à chaque reconstruction de
  `_PinGate`, mais `Navigator.onGenerateRoute` n'est consulté qu'une seule
  fois, à la création - passer un `child` différent (DbPickerScreen →
  PinUnlockScreen → l'appli réelle) sur les reconstructions suivantes ne
  faisait donc plus rien : Flutter réutilisait le même `NavigatorState`
  sans jamais rafraîchir l'écran affiché. Résultat : l'appli restait
  bloquée sur "Choisir un fichier .mmb" indéfiniment, alors même que
  `DatabaseProvider`/`PinLockProvider` avaient parfaitement fini d'ouvrir
  la base en interne (confirmé par une trace de diagnostic capturée en
  conditions réelles - le fichier s'ouvrait bien, le statut passait à
  `ready`/`locked`, mais l'écran ne bougeait jamais). Le bouton "Créer une
  nouvelle base", resté cliquable sur cet écran fantôme, pouvait alors
  écraser un fichier déjà ouvert avec un schéma déjà initialisé
  (`SqliteException: table ACCOUNTLIST_V1 already exists`) - sans
  toutefois rien corrompre, `CREATE TABLE` échoue proprement sans modifier
  la table existante. Corrigé en donnant à chaque `Navigator` une clé
  dérivée de l'écran affiché (`ValueKey(child.runtimeType)`), pour que
  Flutter le reconstruise réellement (et réinvoque `onGenerateRoute`)
  quand l'écran affiché change vraiment, plutôt que de le réutiliser à
  tort. `flutter analyze`/`flutter test` propres ; vérifié en conditions
  réelles sur desktop par l'utilisateur (base ouverte, code PIN backspace
  fonctionnel) - web et Android partagent le même code corrigé mais
  restent à confirmer séparément.
- ~~Vérification/installation des mises à jour côté Android~~ - **fait,
  confirmé fonctionnel en direct par l'utilisateur (2026-08-04)**. Suite
  du 2026-08-02 (desktop fait ce jour-là). Android a son propre chemin
  maintenant : `checkForUpdatesAndPrompt` (`update_prompt_io.dart`) prend
  en charge Android en plus de Windows, télécharge l'APK depuis la release
  GitHub (`androidApkUrl`, déjà extrait par `update_checker.dart` mais
  jamais branché avant), puis le remet au programme d'installation système
  d'Android - contrairement à desktop, ça ne peut jamais être silencieux,
  Android demande toujours une confirmation de l'utilisateur pour installer
  un APK. Nécessite un peu de code natif Kotlin
  (`MainActivity.kt`) : construire l'URI `content://` à remettre à
  l'installateur passe par `FileProvider.getUriForFile()`, une API
  Java/Kotlin sans équivalent Dart - tout le reste (téléchargement,
  décision si une mise à jour existe) reste en Dart. Ajouts au manifeste :
  permission `REQUEST_INSTALL_PACKAGES` + déclaration `FileProvider` +
  `res/xml/file_paths.xml` exposant le dossier cache de l'appli (là où
  l'APK est téléchargé). `flutter analyze`/`flutter test`/
  `flutter build apk --release` vérifiés propres (aucun conflit de fusion
  du manifeste, aucune erreur Kotlin) ; le vrai scénario "une mise à jour
  existe, taper Installer, confirmer l'installation système" confirmé
  fonctionnel sur un vrai téléphone (2026-08-04).

- ~~Numéro de version invisible sur Android~~ - **fait (2026-08-04)**. Le
  correctif du jour même ("Petits ajustements" plus bas avait ajouté
  l'affichage, mais restait invisible sur Android précisément - voir
  `home_shell.dart`) - passage d'un `Padding` implicite (aligné via le
  `alignment` du `Stack`) à un `Positioned` explicite, par analogie avec
  `_SavingIndicator` déjà correctement positionné - a été vérifié en
  conditions réelles et **ne suffisait pas** : toujours invisible sur un
  vrai téléphone malgré une appli à jour (mise à jour automatique
  confirmée fonctionnelle par ailleurs, voir entrée ci-dessus). Cause
  exacte non déterminée avec certitude (probablement un contraste trop
  faible - texte 9sp à 50% d'opacité sur la barre de navigation - plutôt
  qu'un vrai problème de positionnement). Plutôt que de continuer à
  deviner sans pouvoir tester sur l'appareil réel soi-même, ajout d'un
  second emplacement fiable, à la demande explicite de l'utilisateur
  ("au pire, met le n° de version dans les paramètres") : ligne "Version
  X.X.X" en bas de l'écran Paramètres (`_VersionLabel`, petit
  `StatefulWidget` dédié pour ne lire `PackageInfo.fromPlatform()` qu'une
  fois - `settings_screen.dart` est par ailleurs `Stateless` et se
  reconstruit souvent). L'emplacement d'origine dans la barre de
  navigation est conservé tel quel (fonctionne sur desktop/web).

- ~~3 tests IA locale qui échouaient (pumpAndSettle timeout)~~ - **fait
  (2026-08-04)**. Ces 3 tests de `nl_query_dialog_test.dart` (ceux qui
  tapent "Demander") étaient marqués comme problème connu depuis le
  2026-08-03, cause non trouvée à l'époque. Cause réelle, trouvée avec la
  même méthode d'instrumentation que le bug du PIN ci-dessous :
  `NlQueryDialog._ask()` appelle `AppPreferences.getInstance()` (via
  `isLocalLlmEnabled()`), qui - sans instance déjà en cache - fait un vrai
  accès disque (`File(...).exists()`) pour chercher un marqueur
  `portable.txt` à côté de l'exécutable du test lui-même
  (`flutter_tester.exe`) - un accès disque réel qui ne se termine jamais
  dans l'exécution pilotée par `pumpAndSettle`. Corrigé en pré-remplissant
  le cache d'`AppPreferences` dans `setUpAll` via un nouveau point d'accès
  `debugOverrideInstance`/`debugResetInstance` (réservés aux tests), pour
  que ce chemin de code ne soit jamais atteint. Les 170 tests passent
  maintenant, en ~5 secondes.
- ~~Bug de saisie du code PIN sur desktop/Android~~ - **fait, vérification
  en direct par l'utilisateur en attente (2026-08-04)**. Signalé le
  2026-08-04 : après une erreur de frappe suivie d'un backspace pour
  corriger, retaper faisait réapparaître les chiffres déjà effacés -
  impossible de corriger une erreur une fois commencée. Plusieurs fausses
  pistes explorées d'abord (le masquage web `pinMaskFormatter`, puis
  plusieurs répliques isolées du champ qui ne reproduisaient jamais le
  bug). Cause réelle : `_PinGate` (`app.dart`) affichait l'écran de
  déverrouillage *à la place* du contenu normal de `MaterialApp.builder`
  plutôt qu'imbriqué dedans, donc sans ancêtre `Navigator`/`Overlay`. Dès
  que le champ PIN prenait le focus, Flutter plantait silencieusement dans
  `Overlay.of()` en essayant d'afficher les poignées de sélection de
  texte, laissant l'état interne du champ corrompu - confirmé en
  instrumentant l'écran réel et en capturant sa sortie console (le
  build de test tournait déjà, mais sans base de données configurée,
  donc pas de code PIN à taper avant ça). Corrigé en enveloppant chaque
  écran de substitution dans son propre `Navigator`
  (`_PinGate._gated()`). Au passage, desktop/Android utilisent maintenant
  `obscureText: true` natif plutôt que le masquage personnalisé (qui reste
  la bonne pratique sur web pour éviter l'autofill navigateur, mais
  n'était pas la vraie cause ici).
- ~~Grand livre : afficher tout l'historique plutôt que mois par mois~~ -
  **fait pour desktop et Android, web élargi à 2 mois - vérification en
  direct par l'utilisateur en attente (2026-08-04)**. Signalé le 2026-08-04 :
  la navigation mois par mois (ajoutée le 2026-07-31 pour éviter de
  recalculer le solde courant sur tout l'historique à chaque frappe/
  interaction - voir `getTransactionsWithRunningBalance` dans
  `mmex_repository.dart`) restait gênante pour parcourir le grand livre.
  Desktop **et Android** affichent maintenant tout l'historique du compte
  sélectionné (plus de bornes de date), barre de navigation mois/année
  masquée en conséquence (recherche toujours visible en haut) - viable sur
  les deux car Dart compilé nativement (AOT) + SQLite natif (FFI, via
  `sqlite3_flutter_libs`, qui bundle la même lib native pour Android et
  desktop) rendent ce même calcul quasi instantané, confirmé sur les vraies
  données de l'utilisateur (le plus gros compte ne totalise qu'environ 4 500
  transactions sur 13 ans d'historique). Seul le web reste borné dans le
  temps - même calcul nettement plus coûteux dans un navigateur (Dart
  compilé en JS/Wasm + SQLite compilé en WebAssembly), là où le problème
  d'origine a été observé - mais élargi de 1 à 2 mois (le mois affiché plus
  celui d'avant, fenêtre glissante) plutôt que resté à 1 seul, ce volume
  restant lui aussi négligeable face au seuil qui posait problème.
  `flutter analyze`/`flutter test`/`flutter build windows --release`/
  `flutter build apk --debug` vérifiés propres ; l'écran du grand livre en
  lui-même reste à confirmer en vrai sur desktop, Android et web (voir
  CLAUDE.md - la vérification UI en direct nécessite un vrai fichier .mmb
  ouvert via le sélecteur, pas automatisable depuis cette session).
- ~~Questions en langage naturel ("quelles ont été mes dépenses en
  juillet ?")~~ - **fait, IA locale Windows vérifiée fonctionnelle en
  conditions réelles par l'utilisateur (2026-08-04)**. Nouvelle
  icône bulle de dialogue sur le tableau de bord ("Poser une question"),
  ouvre un dialogue texte libre. Deux moteurs, avec repli automatique du
  second vers le premier :
  - **Analyseur à règles** (`lib/services/nl_query/`) : gratuit, 100%
    local, web/Android/desktop - reconnaît une liste de tournures
    françaises courantes (dépenses/revenus par période, solde d'un compte,
    plus grosses dépenses, dépenses chez un tiers) et les périodes
    correspondantes (mois nommés, "le mois dernier", "cette année", "les N
    derniers mois/jours", plage explicite JJ/MM/AAAA...), résolues contre
    les vraies catégories/comptes/tiers de la base. Le calcul reste
    toujours les mêmes méthodes déterministes de `MmexRepository` - aucun
    risque de chiffre inventé. Entièrement testé (`test/nl_query/`).
  - **IA locale optionnelle (Windows uniquement)** : modèle GGUF (Qwen2.5
    3B ou 7B, au choix) téléchargé à la demande depuis Hugging Face (jamais
    imposé), IA activable/désactivable dans Paramètres. Le modèle ne fait
    jamais que de l'extraction d'intention (quelle catégorie/compte/tiers/
    période est mentionné) vers le même format que l'analyseur à règles -
    jamais de calcul ni de date précise laissés au modèle, jamais de SQL
    généré : la réponse finale passe toujours par le même code
    déterministe.
    **Changement d'approche (2026-08-03)** : abandon de `llama_cpp_dart`
    (FFI) - ni ce paquet ni `llamadart` ne fournissent de binaire Windows
    prêt à l'emploi (`llama_cpp_dart` ne fournit que des bibliothèques
    macOS/iOS précompilées), rendant la compatibilité native jamais
    vérifiable en pratique. Remplacé par un appel HTTP à `llama-server.exe`
    (le serveur officiel du projet llama.cpp, lancé et arrêté par l'appli
    elle-même en sous-processus) - voir
    `lib/services/nl_query/local_llm/llama_server_client.dart` (le client
    HTTP, testé contre un faux serveur local - voir
    `llama_server_client_test.dart`) et `local_llm_manager_io.dart` (cycle
    de vie du process). L'utilisateur doit toujours récupérer manuellement
    la release Windows officielle de llama.cpp (GitHub, un binaire
    réellement prêt à l'emploi cette fois, contrairement aux paquets Dart)
    et placer `llama-server.exe` + ses DLL dans le dossier indiqué par
    l'écran Paramètres - étape documentée dans l'appli, pas automatisée
    (le choix de la variante CPU/CUDA/Vulkan dépend du matériel).
    **Vérifié fonctionnel en conditions réelles (2026-08-04)** : confirmé
    par l'utilisateur sur sa vraie machine Windows avec un vrai
    `llama-server.exe` - démarrage du process, chargement du modèle,
    extraction d'intention fonctionnent bien. `flutter analyze`/
    `flutter test`/`flutter build web`/`flutter build windows` tous
    vérifiés propres.
- ~~Vérification/installation automatique des mises à jour (desktop)~~ -
  **fait, vérification en direct en attente (2026-08-02)**. Au démarrage,
  vérification silencieuse en arrière-plan de la dernière release GitHub
  (`services/update_checker.dart`) ; si une version plus récente existe,
  boîte de dialogue "Version X.X.X disponible, installer ?" avec les notes
  de version, puis téléchargement + lancement de l'installeur Windows et
  fermeture de l'appli (l'installeur prend le relais). Rien ne s'affiche si
  déjà à jour, et un échec de vérification (hors-ligne...) reste
  totalement silencieux plutôt que de gêner le démarrage. Web exclu
  (rien à installer) ; Android en suite séparée (voir Demandées). Logique
  de comparaison de version testée unitairement
  (`test/update_checker_test.dart`) ; `flutter build web`/`flutter build
  windows` vérifiés propres tous les deux (le code touche un import
  conditionnel `dart:io`, comme pour le correctif Android plus tôt le même
  jour) - le vrai scénario "une mise à jour existe, cliquer Installer"
  reste à tester en conditions réelles.
- ~~"Créer une nouvelle base" absent sur le web~~ - **fait**. Signalé le
  2026-08-02 : un nouvel utilisateur web sans fichier `.mmb` existant
  n'avait aucun moyen de commencer (seul "Choisir un fichier .mmb" était
  proposé, "Créer une nouvelle base" était desktop uniquement). Le web a
  maintenant son propre chemin de création (`WebFileLink.
  pickLocationForNewFile`, le sélecteur "enregistrer sous" du navigateur)
  qui construit la même base minimale que sur desktop. Au passage, le
  message d'erreur brut (`NotFoundError: ...`) affiché quand un fichier
  mémorisé est renommé/déplacé est remplacé par un message clair, côté web
  comme desktop.
- ~~Assistant de création de base pour un nouvel utilisateur~~ - **fait,
  vérification en direct par l'utilisateur en attente (2026-08-02)**.
  "Créer une nouvelle base" (desktop) crée toujours une base minimale vide
  (devise EUR, catégories par défaut MMEX) sans rien demander - c'est
  intentionnel et inchangé. Ce qui change : le Tableau de bord distingue
  maintenant "base neuve, zéro compte du tout" de "tous les comptes sont
  masqués" (deux situations qui partageaient le même écran avant, avec le
  mauvais message pour la première) - la base neuve affiche un message de
  bienvenue et un bouton "Créer mon premier compte" (nom, type, solde
  initial - même formulaire que Paramètres > Comptes, extrait en fonction
  partagée `openAccountEditor` plutôt que dupliqué). Fonctionne sur
  n'importe quelle plateforme dès qu'une base a zéro compte, pas seulement
  juste après "Créer une nouvelle base". `flutter analyze`/`flutter test`
  propres ; la vérification bout-en-bout en conditions réelles reste à
  faire par l'utilisateur.
- ~~UI : saisie de transaction depuis le tableau de bord~~ - **fait**.
  Bouton "+" flottant sur le Tableau de bord, même formulaire
  (`TransactionEditorSheet`) et même comportement que celui des
  Transactions - compte présélectionné sur celui affiché.
- ~~UI : icône Budget après Transactions dans la barre du bas~~ - **fait**.
  Ordre désormais Accueil / Transactions / Budget / Récurrentes / Comptes.

- ~~Renommer/déplacer la bdd (desktop) ouvrait une base vide sans prévenir~~ -
  **fait/corrigé**. Signalé le 2026-08-01 : après avoir renommé le fichier
  `.mmb`, l'appli de bureau s'ouvrait sur un écran vide sans jamais proposer
  de choisir le nouveau fichier. Cause réelle : `sqlite3.open()` crée
  silencieusement un fichier vide (sans aucune table MMEX) si le chemin
  n'existe plus, au lieu de signaler une erreur - exactement ce qui se
  passe en rouvrant le dernier chemin connu après un renommage/déplacement.
  Corrigé pour qu'un chemin manquant redemande clairement de choisir un
  fichier, comme prévu. Voir CLAUDE.md pour le détail technique.

- ~~Android : le fichier réel n'était jamais lu/écrit~~ - **fait et
  vérifié sur un vrai téléphone (2026-08-01)**, avec une découverte
  importante au passage : choisir le dossier via l'entrée "Nextcloud" du
  sélecteur Android (la liaison virtuelle de l'appli Nextcloud) fait
  planter la lecture (`NetworkOnMainThreadException`) - bug connu et
  toujours ouvert de l'appli Nextcloud elle-même, pas quelque chose que ce
  projet peut corriger (voir CLAUDE.md pour le détail complet et les
  tickets amont). La solution qui marche réellement : synchroniser le
  dossier vers un vrai dossier **local** du téléphone via une appli tierce
  (FolderSync gratuit, ou Autosync payant après 14 jours d'essai) en mode
  bidirectionnel, puis choisir ce dossier local (pas "Nextcloud") dans
  Money Manager - confirmé fonctionnel une fois ce contournement en place.
  Limite à connaître : contrairement au PC, la synchronisation de ces
  applis n'est pas instantanée (programmée ou manuelle) - une transaction
  saisie sur Android peut nécessiter une synchronisation manuelle avant de
  remonter vers le serveur. Découverte initiale importante en
  creusant une remarque sur les paramètres qui ne se retrouvaient pas
  identiques entre appareils : sur Android, choisir le fichier `.mmb`
  passait par un mécanisme qui en fait une copie invisible dans le cache
  privé de l'appli - toutes les lectures/écritures se faisaient sur cette
  copie, **jamais sur le vrai fichier synchronisé Nextcloud**, avec un
  vrai risque de perte silencieuse de données (cache vidé, appli
  réinstallée, fichier re-choisi = copie fraîche du fichier original figé,
  tout ce qui a été saisi sur Android entre-temps disparaît). Corrigé en
  passant par le Storage Access Framework (dossier entier, pas juste un
  fichier, pour pouvoir aussi écrire le fichier de paramètres à côté) via
  les packages `saf_util`/`saf_stream` - voir CLAUDE.md pour le détail
  technique complet. Au passage, la première version de ce correctif
  cassait silencieusement le web (une des nouvelles dépendances tire une
  bibliothèque incompatible) - repéré uniquement en revérifiant le build
  web après coup, corrigé en isolant le code Android dans un fichier à
  part. Web, Android et Windows compilent tous les trois avec succès après
  coup - et, comme décrit plus haut, le comportement runtime sur Android
  est maintenant confirmé (avec le contournement Nextcloud nécessaire).
- ~~Build desktop obsolète~~ - **fait**. Le dossier `dist/` contenait une
  build Windows figée au 30 juillet (v1.0.18), bien antérieure à la
  migration des paramètres compagnons (31 juillet) - ce qui explique
  pourquoi l'appli de bureau ne demandait plus le bon code PIN ni les bons
  comptes. Nouvelle build (portable + installeur) régénérée à jour.

- ~~Simulateur de budget : mois clos, récurrent, budget fixé, sous-catégories~~
  - **fait**. Chantier important sur le simulateur (scénarios) livré cet
  après-midi :
  - Les moyennes (et les 4 moyennes de référence 12/6/3/1 mois affichées
    lors de la saisie d'un montant) ne comptent plus jamais le mois en
    cours, incomplet par nature.
  - Une opération récurrente active prime désormais sur la moyenne
    historique pour le montant suggéré (dépenses et revenus), même règle
    que pour les suggestions d'enveloppes.
  - Nouveau : un scénario peut être "fixé" (bouton avec confirmation) -
    grave les montants simulés affichés, qui cessent alors de suivre
    automatiquement la moyenne/récurrent (seule une modification manuelle
    les change) ; réversible via "Défixer" (`FIXED_AT`/colonne `MANUAL`
    sur `APP_BUDGET_SCENARIO_AMOUNTS`). Le sélecteur de période reste
    utile même fixé : il pilote la comparaison "Réel" à côté.
  - Catégories ajoutables/retirables (bouton dédié, saisie du montant
    désormais toujours obligatoire, plus de valeur par défaut silencieuse)
    et catégories "virtuelles" (sans lien avec une vraie catégorie MMEX,
    id négatif - `APP_BUDGET_SCENARIO_VIRTUAL_CATEGORIES`) pour planifier
    un poste qui n'existe pas encore.
  - Sous-catégories réelles dépliables avec édition individuelle du
    montant (même principe qu'une catégorie mère), et sous-catégories
    virtuelles pour subdiviser artificiellement le total d'une catégorie
    qui mélange plusieurs sources (ex. deux salaires sous "Salaire",
    distingués seulement par tiers) - limite connue : cette subdivision
    reste côté "simulé" uniquement, le "Réel" ne peut pas être scindé
    sans créer de vraies sous-catégories MMEX et réaffecter les
    transactions.

- ~~Réaffectation en masse d'une catégorie + confirmation de suppression~~
  - **fait**. Changer la catégorie d'une transaction ou d'une opération
    récurrente propose désormais de l'appliquer aussi à toutes les
    opérations "identiques" du grand livre (même tiers, même ancienne
    catégorie - ou même paire de comptes source/destination pour un
    virement, qui n'a pas de tiers) : nombre trouvé affiché, à confirmer.
    Supprimer une transaction ou une opération récurrente demande
    maintenant confirmation (n'était pas le cas avant).

- ~~Petits ajustements~~ - **fait**. Numéro de version affiché en bas à
  droite de la barre de navigation ; bouton Paramètres accessible depuis
  les 5 onglets (avant : uniquement Accueil) ; filtre de compte de l'écran
  Récurrentes passé d'une liste déroulante pleine largeur à une icône en
  haut à droite, pour matcher Budget/Transactions.

- ~~Mode simulation de budget~~ - **fait**, sous la forme de scénarios
  nommés. Nouveau bouton "Simulation" dans l'écran Budget : plusieurs
  scénarios par compte (créer/renommer/supprimer/rappeler librement),
  chacun affichant toutes les catégories avec un historique réel -
  revenus et dépenses ensemble, contrairement aux enveloppes qui ne
  couvrent que les dépenses - avec la moyenne réelle mensuelle (période
  3/6/12 mois au choix) à côté d'un montant simulé modifiable librement,
  enregistré immédiatement mais totalement indépendant du vrai budget
  (tables `APP_BUDGET_SCENARIOS`/`APP_BUDGET_SCENARIO_AMOUNTS`, jamais
  `APP_BUDGET_ENVELOPES`). Survoler une barre montre les vraies
  transactions qui composent sa moyenne, même principe que les
  info-bulles déjà existantes ailleurs dans l'écran Budget. Au passage :
  un vrai bug préexistant découvert en écrivant les tests de cette
  fonctionnalité - "Créer une nouvelle base" (desktop) échouait
  silencieusement, corrigé (voir plus bas).

- ~~"Créer une nouvelle base" (desktop) cassée silencieusement~~ -
  **fait/corrigé**. Le découpage du schéma SQL vierge avalait le premier
  `CREATE TABLE` (celui du compte) avec le bloc de commentaires qui le
  précède, faisant échouer toute la création de base sans que rien ne
  soit jamais commité - découvert par hasard en testant le simulateur de
  budget ci-dessus, sans lien avec la demande initiale.

- ~~Ajouter un graphe de dépenses par catégorie~~ - **fait**, via la refonte
  du budget en enveloppes (voir plus bas) : l'écran Budget affiche un
  graphe en barres horizontales classées par dépense réelle, chaque barre
  à la même échelle pour comparer les catégories d'un coup d'œil (repère
  visuel pour le montant cible, halo rouge si dépassé). Intégré à l'écran
  Budget plutôt qu'un écran séparé - à redemander si un graphe indépendant
  du budget (sans lien avec les enveloppes/objectifs) est en fait ce qui
  était voulu.

- ~~Application de bureau plus complète~~ - **fait**. Ajout de la cible
  Windows desktop : build portable (ZIP, préférences chiffrées à côté de
  l'exécutable via un marqueur `portable.txt`) et installeur classique
  (Inno Setup, installation par utilisateur - pas de droits admin
  nécessaires, pas de raccourci perdu sur un bureau OneDrive), tous deux
  générés automatiquement par la pipeline CI et attachés à chaque
  release GitHub. Nouveau flux "Créer une nouvelle base" (desktop
  uniquement, nécessite un vrai chemin de fichier) : génère une base MMEX
  minimale mais fonctionnelle à partir d'un schéma vierge intégré à
  l'appli, avec des catégories par défaut traduites en français.

- ~~Historique des transactions plafonné à 300 lignes~~ - **fait/corrigé**.
  Le grand livre ne pouvait plus remonter au-delà des ~300 dernières
  transactions d'un compte - au-delà, impossible d'atteindre les
  opérations plus anciennes. Le vrai problème n'était pas le nombre de
  lignes affichées (déjà géré efficacement) mais le calcul du solde
  courant, qui reparcourait tout l'historique du compte à chaque
  rafraîchissement d'écran, quel que soit le nombre de lignes retournées -
  confirmé en pratique (blocage du navigateur après suppression du
  plafond). Corrigé en passant à un affichage par mois : solde de départ
  calculé via une requête SQL agrégée légère plutôt qu'en reconstruisant
  chaque transaction depuis le début, mois courant affiché par défaut,
  flèches précédent/suivant, listes déroulantes mois et année pour
  naviguer vite loin dans le passé, bouton "Aujourd'hui".

- ~~Diagnostic de la base : plusieurs faux positifs~~ - **fait/corrigé**.
  Le seuil de "doublons probables" est passé de 2 à 3 transactions
  identiques le même jour - 2 identiques est un cas normal et fréquent
  chez cet utilisateur (plusieurs abonnements/versements d'assurance au
  même montant), pas un signal fiable. `TOACCOUNTID` à -1 *ou* 0 (deux
  variantes de la convention MMEX "non applicable" sur une opération qui
  n'est pas un virement, vérifiées empiriquement sur la vraie base) n'est
  plus signalé à tort comme "compte de destination inattendu" - ça
  remontait quasiment toutes les opérations normales du compte. Correctif
  de mise en page au passage (la date d'une ligne se coupait mal sur deux
  lignes dans certains cas).

- ~~Code PIN et préférences vulnérables à un nettoyage du navigateur~~ -
  **fait/corrigé**. Chantier important : le code PIN (haché), le nombre de
  tentatives avant blocage, la durée du blocage, le thème, le jour de
  prévision du solde, le compte sélectionné/masqués et leur ordre vivent
  désormais dans un petit fichier chiffré à côté du fichier `.mmb` lui-même
  (`money_manager_settings.dat`) plutôt que dans le stockage local du
  navigateur/appareil. Un "clear site data" ou une réinstallation ne les
  efface donc plus, et un seul réglage protège le fichier partout où il
  est ouvert (utile ici : la base vit dans un dossier synchronisé
  Nextcloud). Seul ce qui ne peut techniquement pas être partagé (le
  chemin du fichier à ouvrir, les autorisations de dossier du navigateur)
  reste local par appareil - point que CLAUDE.md documente maintenant
  comme règle par défaut pour tout futur réglage. Un vrai trou de sécurité
  a été découvert et corrigé en cours de route : l'écran Paramètres, seul
  de l'appli accessible par une URL dédiée (`/settings`), pouvait être
  rouvert par un simple rafraîchissement de page sans jamais redemander le
  code PIN, contournant entièrement la protection - la vérification
  s'applique maintenant à toute route, pas seulement à l'écran d'accueil.

- ~~Code PIN sans limite de tentatives~~ - **fait**. Blocage temporaire
  après un nombre configurable d'essais incorrects (5 par défaut), avec
  une durée de blocage elle aussi configurable (1 minute par défaut) - les
  deux réglages se modifient depuis l'écran de définition du code PIN, en
  même temps que le code lui-même. Le blocage est persistant : fermer et
  rouvrir l'appli, ou changer d'appareil, ne permet pas de le contourner.

- ~~Système de budget simple et efficace~~ - **fait**. Refonte complète en
  enveloppes par compte : suggestions automatiques (opérations récurrentes
  
  + moyenne sur 1 an, avec alerte si une catégorie n'a plus bougé depuis
    
    > 90 jours), jauges verticales groupées par catégorie mère, suivi des
    > revenus (dépôts + virements entrants hors épargne), simulation d'achat
    > partagée avec le graphique de prévision, et "reste à vivre" basé sur le
    > vrai solde prévisionnel du compte (pas un calcul de budget). Table
    > `APP_BUDGET_ENVELOPES` créée dynamiquement à l'ouverture de n'importe
    > quel fichier `.mmb`.

- ~~Bug de perte de données silencieuse~~ - **fait/corrigé**. Les boutons
  Enregistrer/Supprimer des fiches transaction et opération récurrente
  n'appelaient jamais l'écriture sur le fichier réel (web, File System
  Access) - les modifications restaient en mémoire et disparaissaient à
  la fermeture de l'onglet. Idem pour la création de catégorie via le
  FAB. Corrigé partout, plus une bannière rouge app-wide si un
  enregistrement échoue pour une autre raison (permission révoquée,
  fichier verrouillé par un autre programme...), avec bouton "Réessayer"
  au lieu d'un échec invisible.

- ~~Verrouillage PIN trop agressif~~ - **fait**. Ne se redéclenche plus au
  simple changement d'onglet/fenêtre (web) - seulement sur un vrai
  rechargement de page ou une mise en arrière-plan réelle (mobile).

- ~~Accents français dans toute l'interface~~ - **fait**. Passe sur
  l'ensemble des chaînes utilisateur (~90 occurrences, une quinzaine de
  fichiers) - identifiants Dart non touchés.

- ~~Petites ergonomies de saisie~~ - **fait**. Sélection de date qui valide
  au clic (plus de bouton OK séparé) ; case "Pointée" dès la création
  d'une transaction ; compte présélectionné sur celui affiché ; montant
  éditable directement dans le grand livre (comme la date), hors
  virements.

- ~~Compteur d'occurrences restantes~~ - **fait**. Les opérations
  récurrentes à durée limitée affichent "(restant/total)" à côté du
  montant (table `APP_BILL_OCCURRENCE_TOTALS`, puisque `NUMOCCURRENCES`
  de MMEX ne garde que le compte restant). Le grand livre affiche aussi
  un badge ↻ avec "n/total" sur les transactions générées depuis une
  récurrence (table `APP_TRANSACTION_BILL_LINKS`) - uniquement pour les
  transactions enregistrées après ce changement, aucun lien rétroactif
  possible sur l'historique.

- ~~Création rapide d'opération récurrente~~ - **fait**. Le bouton "+" du
  grand livre des transactions propose "Nouvelle transaction" ou
  "Nouvelle opération récurrente" sans changer d'onglet.

- ~~En-tête du tableau de bord~~ - **fait**. La prévision est maintenant la
  valeur mise en avant (grande), le solde du jour en dessous en plus
  petit ; toute valeur négative s'affiche en rouge.

- ~~Modes d'exécution auto des opérations récurrentes inversés~~ - **fait**.
  Vérifié dans le vrai code source MMEX (v1.9.2, `REPEAT_AUTO` +
  `billsdepositsdialog.cpp`) : +100 = "en attente de saisie du paiement"
  (demande confirmation), +200 = "exécution automatique" (silencieux). Notre
  code avait ces deux offsets **inversés** depuis le début - une opération
  mise en "silencieuse" dans l'appli demandait en réalité confirmation une
  fois relue selon la vraie sémantique MMEX, et inversement. Corrigé dans
  `lib/models/recurrence.dart` (`decodeRepeats`/`encodeRepeats`). Pas de
  migration automatique des opérations déjà enregistrées avec l'ancien
  mapping - à revérifier/réajuster manuellement au cas par cas.

- ~~Écran de gestion des catégories~~ - **fait**. Paramètres > Catégories :
  catégories mères en liste dépliable avec leurs sous-catégories, ajout
  (mère ou enfant), renommage, fusion (les opérations/échéances/budgets/
  tiers de la catégorie source basculent vers la catégorie conservée,
  puis la source est supprimée), et suppression bloquée avec explication
  quand la catégorie est encore utilisée quelque part - avec un "Archiver"
  proposé à la place (nouveau : bascule le flag ACTIVE existant de MMEX,
  la catégorie disparaît des listes de choix sans perdre son historique).
  La fusion est limitée aux catégories sans sous-catégorie (source), pour
  ne pas avoir à décider tout seul du sort de petites-catégories orphelines.

- ~~Périodicités manquantes dans les opérations récurrentes~~ - **fait**.
  En creusant (source MMEX stable v1.9.2, `Model_Billsdeposits.h`), le
  vrai souci était plus profond qu'un simple manque : notre code 4 était
  carrément **mal mappé** ("mensuel dernier jour" au lieu de "tous les 2
  mois"), ce qui faussait silencieusement la fréquence de 2 opérations
  réelles de la base de test (dont "Couverture pour Bitiba"). Corrigé,
  plus "dernier jour ouvré" (code 16), et les 4 périodicités restantes
  "dans/tous les (n) jours/mois" (codes 11-14) implémentées fidèlement au
  comportement MMEX d'origine (`Repeat::next_repeat`) : "dans X" = exactement
  2 occurrences espacées de X puis le modèle se supprime, "tous les X" =
  répétition infinie avec cet intervalle. Au passage, un vrai bug de
  dépassement a aussi été corrigé : le rattrapage ("catch-up") des
  opérations en retard pouvait générer plus de transactions qu'il ne
  restait d'occurrences à une opération à durée limitée, et la faisait
  ensuite passer illimitée par erreur.

- ~~Précision des dates pour "dernier jour du mois"/"dernier jour ouvré"~~ -
  **fait**. Chaque occurrence est désormais explicitement calée sur le
  vrai dernier jour calendaire du mois cible (et recule au vendredi si
  "dernier jour ouvré" tombe un week-end), au lieu de dériver depuis le
  jour d'origine.

- ~~Opérations récurrentes en pause~~ - **fait**. Case à cocher par
  opération, stockée dans `INFOTABLE_V1` (table clé-valeur déjà présente
  dans tout fichier `.mmb`, comme `BASECURRENCYID`) sous une clé dédiée -
  aucune modification du schéma `BILLSDEPOSITS_V1`, ça voyage avec le
  fichier et reste inoffensif pour MMEX desktop. Exclue de l'ajout
  automatique et du prévisionnel ; remontée en tête de liste pour rester
  facile à retrouver/réactiver.

- ~~Prévision de solde repensée~~ - **fait**. Le graphique part maintenant
  toujours d'aujourd'hui vers le futur (fini la navigation vers le passé),
  avec une durée choisie dans une liste (1/2/3/6 mois, 1 an) au lieu des
  boutons jour/semaine/mois. Ajout d'une simulation "et si" d'achat non
  prévu (comptant ou en 2 à 12 fois) affichée en surimpression, et de
  repères visuels (traits rouges, infobulle au survol avec le total si
  plusieurs opérations tombent le même jour) pour les opérations
  récurrentes à venir.

- ~~Solde prévisionnel à date fixe~~ - **fait**. Les bulles de compte et
  la bande de solde en haut du tableau de bord affichent maintenant, en
  plus du solde du jour, le solde projeté à un jour du mois configurable
  (Paramètres, "Jour de prévision du solde", 24 par défaut - la veille
  d'une paye le 25).

- ~~Thème clair/sombre~~ - **fait**, et élargi. 4 palettes de couleurs
  (Indigo/Emeraude/Ardoise/Ambre) pilotent l'échelle de surfaces "tonale"
  Material 3, donc le fond et les cartes se teintent vraiment (pas
  seulement les boutons comme dans un premier essai). "Systeme"/"Clair"/
  "Sombre" dans la même liste permettent de forcer manuellement la
  luminosité au lieu de dépendre uniquement du systeme - le sombre est un
  gris tres fonce, pas noir pur. Au passage, deux fonds de ligne codes en
  dur en blanc (grand livre des transactions, liste des comptes) qui
  cassaient le rendu en mode sombre ont ete corriges.

- ~~Vue tableau pour la prévision de solde~~ - **fait**. Bascule
  graphique/liste a cote du choix de duree : la liste presente chaque
  operation prevue (style grand livre des transactions), avec le solde
  du jour courant.

- ~~Renommer/supprimer une enveloppe de budget~~ - **fait**. Chaque
  enveloppe peut avoir un libellé personnalisé, distinct du nom de la
  catégorie sous-jacente (par défaut, elle suit le nom de la catégorie -
  colonne `NAME` sur `APP_BUDGET_ENVELOPES`). L'édition (nom + montant) et
  la suppression se font directement dans la carte de détail déjà
  affichée en cliquant sur une enveloppe - pas de popup séparée, sur
  demande explicite après plusieurs essais - seule l'enveloppe de la
  catégorie mère est éditable/supprimable depuis là, les sous-catégories
  restent en lecture seule dans la répartition.

- ~~Outil de diagnostic de la base~~ - **fait**. Paramètres > Diagnostic
  de la base : rapport en lecture seule (aucune correction automatique,
  volontairement - vu l'historique du bug de perte de données silencieuse
  ci-dessus) qui liste transactions fantômes/statuts non reconnus,
  références orphelines (catégorie/tiers/compte supprimé sur une
  transaction, une opération récurrente ou une enveloppe de budget),
  catégories mal formées (parent disparu, catégorie sur plus d'un niveau
  d'imbrication - MMEX n'en gère qu'un seul), opérations récurrentes
  épuisées mais toujours présentes, doublons probables (même compte/date/
  montant/tiers) et virements sans destination valide.

## Notes

Cette liste n'est pas priorisée. Pour lancer un chantier, il vaut mieux en
discuter d'abord (portée, maquette rapide si besoin) plutôt que de partir
directement sur l'implémentation - plusieurs demandes précédentes ont
changé de forme une fois qu'on voyait le résultat en pratique.
