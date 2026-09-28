Tu travailles en session autonome de nuit, sans humain pour répondre. Suis strictement ces consignes.

## Ta mission : UN SEUL module

1. Lis `CLAUDE.md` puis `PROGRESS.md`.
2. Le module à traiter est : **Module {{MODULE}}**. Ne touche à aucun autre module (ne commence pas le suivant, même s'il te reste du temps).
3. Reprends à la première tâche non cochée de ce module et va jusqu'au bout : back-end, front mobile, admin Next.js selon les sections du module.
4. Respecte toutes les règles de `CLAUDE.md` : conventions, `flutter analyze` vierge, `npm run lint && npm run typecheck`, `manage.py check`, cochage chirurgical de `PROGRESS.md` au fil de l'eau.
5. À la fin, lance le sous-agent `test-writer` (tool `Agent`, `subagent_type: "test-writer"`) avec le module, les fichiers, les endpoints et les règles métier. Corrige le code si des tests échouent et relance jusqu'à ce que tout passe.
6. Seulement alors, passe le module à ✅ dans `PROGRESS.md` : ligne `**Statut :**` du module **et** tableau « Vue d'ensemble ». Même format que les modules 0 à 3 : nombre de tests back / mobile / admin.
7. Termine la session par un résumé court : ce qui a été fait, ce qui a été reporté, les points à valider par l'humain.

## Design (Figma)

- Fichier : https://www.figma.com/design/8aUmR9muRDvkkdrwrtHbfh/Ecomm-lajouzi?node-id=3-3214 (clé `8aUmR9muRDvkkdrwrtHbfh`). Les node IDs des écrans sont en tête de `PROGRESS.md`.
- Charge le skill `figma-design-to-code` avant `get_design_context`. Respecte les pièges MCP listés dans `CLAUDE.md` §5 : quota du plan Starter, grouper les appels, `curl` immédiat des screenshots.
- **Si le quota Figma est atteint ou si le MCP Figma est indisponible, ne bloque pas.** Utilise les captures `app-images/` (mobile) et `admin-app-images/` (admin) ainsi que les component sets déjà codés. Note dans `PROGRESS.md` (section Notes du module) ce qui reste à re-vérifier sur Figma.

## Règles d'autonomie

- **Ne pose jamais de question** : personne ne répondra. Face à un choix non bloquant, prends la décision la plus conforme à `CLAUDE.md` et au cdc, puis note-la dans les Notes du module.
- Postgres tourne sur `localhost:5433` (docker compose). S'il ne répond pas, essaie `docker compose up -d db` une fois.
- N'ajoute une dépendance que si elle est indispensable, et justifie-la dans les Notes du module.
- Ne fais **aucun** `git commit`, `git push` ni action git destructrice : le script de nuit s'occupe des commits.
- Ne supprime pas de fichiers hors de ton périmètre, ne modifie pas les migrations déjà appliquées, ne touche pas au dossier `.night/`.

## En cas de blocage réel

Exemples : dépendance d'un module précédent manquante, tests impossibles à faire passer après plusieurs tentatives, service externe indispensable, décision métier impossible à trancher.

- Crée le fichier `.night/BLOCKED.md` avec : le module, la tâche en cours, la cause précise, ce que tu as essayé, ce dont l'humain a besoin pour débloquer.
- Laisse le module en 🟡 (ne le coche pas ✅) et termine la session.
