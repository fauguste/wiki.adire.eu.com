# AGENTS.md

Instructions destinées aux agents de code. `CLAUDE.md` renvoie ici.

## À propos du projet

Site statique <https://wiki.adire.eu.com>, généré par [Hugo](https://gohugo.io)
et publié sur S3 et CloudFront. Dépôt public, licence Apache 2.0, branche
principale `master`.

| Chemin | Contenu |
|---|---|
| `content/` | Pages en Markdown. L'entête `url` fixe l'adresse, `menus` le menu. |
| `layouts/` | Gabarits Hugo |
| `static/` | Fichiers copiés tels quels (images, CSS, `robots.txt`) |
| `hugo.yaml` | Configuration et menus |
| `docker-compose.yml` | Serveur local, et seule source de la version de Hugo |

## Commandes utiles

| Commande | Effet |
|---|---|
| `./scripts/setup-git.sh` | Installer les hooks, les alias et le modèle de commit |
| `docker compose up` | Serveur local sur <http://localhost:4000> |
| `docker compose run --rm web build --panicOnWarning` | Construire le site dans `public/` |
| `pre-commit run --all-files` | Lancer tous les contrôles |

## Conventions de commit

[Conventional Commits](https://www.conventionalcommits.org), vérifiés par
commitlint en local et en CI : `type(portée): sujet`, 100 caractères au plus,
sujet en minuscule et sans point final. Types : `feat`, `fix`, `docs`, `style`,
`refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`. Le titre de la PR
suit le même format.

## Règles

1. Aucun secret dans le dépôt. Un secret poussé par erreur est compromis : le
   régénérer immédiatement.
2. Ne pas contourner les hooks (`--no-verify`) ni désactiver un contrôle pour
   faire passer la CI.
3. Passer par une PR, sans push direct ni force-push sur `master`.
4. Épingler les actions GitHub par SHA et les images par digest : c'est
   Dependabot qui les met à jour.
5. Mettre `persist-credentials: false` sur tout `actions/checkout` qui n'a pas
   besoin de pousser.
6. Déclarer les droits d'écriture sur le seul job qui en a besoin.
7. Installer les outils depuis un fichier verrouillé (`npm ci`,
   `pip install --require-hashes`).
8. Ne pas changer l'adresse d'une page publiée sans ajouter l'ancienne dans
   `aliases`.

## Releases et déploiement

`gh workflow run release-please.yml` ouvre une PR de release. La fusionner,
**puis relancer la même commande**, crée le tag et la release, et met le site en
production. L'inventaire des outils est dans [docs/OUTILS.md](./docs/OUTILS.md).
