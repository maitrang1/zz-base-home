---
title: Exécutez Des Commandes En Direct, Puis Programmez Leur Répétition
date: 2026-09-21
excerpt: Tapez une commande, regardez-la s'exécuter en direct dans votre navigateur. Puis réglez-la pour qu'elle se relance toute seule, avec une minuterie ou un déclencheur de votre choix.
---

**Requiert :** Windows. C'est tout.

Tapez une commande. Cliquez sur exécuter. Regardez-la s'exécuter en direct. Puis dites-lui de se relancer toute seule, quand vous voulez.

## Tapez-La, Regardez-La Tourner

Ouvrez-le comme un site web. Tapez une commande, appuyez sur exécuter, et la sortie s'affiche ligne par ligne, en temps réel. Aucune fenêtre de terminal à chercher. Pas besoin d'attendre la fin pour voir quelque chose.

Démarrez un serveur de la même façon. Il continue de tourner, son journal continue de défiler, et un clic l'arrête proprement. Rien ne reste coincé sur le port.

## Ne La Retapez Plus Jamais

Chaque commande que vous exécutez est enregistrée. Cliquez sur une ancienne pour la relancer.

Mettez une étoile sur celles que vous utilisez souvent. Donnez-leur une étiquette et une couleur, pour les retrouver vite. Ouvrez plusieurs onglets à la fois, chacun avec son propre dossier et son propre historique. Recherchez dans tout, n'importe quel mot, n'importe quelle sortie passée.

## Réglez-La Et Oubliez-La

C'est la partie qu'un terminal ne peut pas faire pour vous.

Choisissez une commande, puis choisissez quand elle s'exécute. Tous les jours à 9h. Une seule fois, à une date de votre choix. Dès que votre ordinateur démarre. Dès qu'un fichier change. Même dès que vous branchez votre chargeur.

Vous n'avez pas à surveiller l'horloge. L'appli le fait pour vous, et exécute la commande à l'instant précis où le moment arrive.

Cliquez sur une tâche à tout moment pour voir sa dernière exécution, et lire sa vraie sortie. Désactivez une tâche sans la supprimer. Réactivez-la plus tard.

<div class="wrap-form">
<form class="cont-form" data-msg="local command runner">
<div class="cont-row">
<input id="cont-email" class="cont-email" type="email" name="email" placeholder="your@email.com" autocomplete="email" required>
<button class="nav-cta form" type="submit">SEND THE CMD RUNNER</button>
</div>
</form>
<p class="cont-status" aria-live="polite"></p>
</div>

> Tapez votre e-mail. Nous vous envoyons un lien vers un fichier zip. À l'intérieur, un dossier, `command-line-local-runner-2/` :
> - `00-start/` — lanceur à double clic, un fichier par système
> - `bin-win/` — le programme (Windows), `cmd-run.exe`
> - `module/` — le planificateur et le moteur de commandes (code source)
> - `shared/` — le serveur web (code source)
> - `ui-webs/` — la page que vous voyez dans votre navigateur
>   - `css/` — styles (`base.css`, `input.css`, `sidebar.css`, `output.css`, `modals.css`, `responsive.css`, `tasks.css`)
>   - `js/` — logique (`state-globals.js`, `tabs-manager.js`, `run-command.js`, `output-display.js`, `history-sidebar.js`, `browse-files.js`, `ui-controls.js`, `tasks-panel.js`, `init-startup.js`)
> - `ui-mini/` — la version panneau flottant (facultative)
> - `.10-documents/` — guide d'installation et étapes d'utilisation

Vous ne devriez pas avoir à vous souvenir d'exécuter une commande, ni à attendre le bon moment. Tapez-la une fois. Laissez-la tourner en direct, ou laissez-la se lancer toute seule.

Régler le minutage à la seconde près m'a pris de vraies heures de travail. Si ça se met à faire vos tâches quotidiennes en silence, un pain au chocolat me ferait bien plaisir là, tout de suite.

Les dons m'aident à construire le prochain. Merci.
