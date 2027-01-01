# Contribuer

## Démarrage

Prérequis : Git, Docker et [pre-commit](https://pre-commit.com/)
(`brew install pre-commit` ou `pipx install pre-commit`).

```bash
git clone https://github.com/fauguste/wiki.adire.eu.com.git
cd wiki.adire.eu.com
./scripts/setup-git.sh   # hooks, alias et modèle de commit
docker compose up        # http://localhost:4000
```

## Proposer une modification

1. Créer une branche depuis `master` : `docs/ma-page`, `fix/mon-correctif`…
2. Committer au format [Conventional Commits](https://www.conventionalcommits.org/fr/),
   avec les alias si vous le souhaitez :

   ```bash
   git docs "ajouter une page sur git stash"   # → docs: ajouter une page sur git stash
   git fix css "corriger le menu mobile"       # → fix(css): corriger le menu mobile
   ```

3. Ouvrir une PR vers `master`, avec un titre au même format : après un squash,
   c'est lui qui devient le message du commit.
4. Attendre que la CI soit verte.

Pour lancer tous les contrôles avant de pousser : `pre-commit run --all-files`.

## Publier une version

1. `gh workflow run release-please.yml` ouvre une PR de release avec le
   changelog. Seuls les commits `feat`, `fix`, `perf`, `revert` et `docs`
   déclenchent une version.
2. Fusionner cette PR.
3. Relancer `gh workflow run release-please.yml` : le tag et la release sont
   créés, puis le site est mis en production.

Pour une vulnérabilité, voir [SECURITY.md](./SECURITY.md).
