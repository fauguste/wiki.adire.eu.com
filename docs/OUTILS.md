# Outillage

| Outil | Usage | Configuration |
|---|---|---|
| [Hugo](https://gohugo.io) | Génère le site. Version fixée par l'image Docker, commune au local et à la CI. | `hugo.yaml`, `docker-compose.yml` |
| [mise](https://mise.jdx.dev) | Versions de Python et Node, pour l'outillage seulement. | `mise.toml` |
| [EditorConfig](https://editorconfig.org) | Indentation, encodage, fins de ligne. | `.editorconfig` |
| [pre-commit](https://pre-commit.com) | Lance les contrôles ci-dessous, en local et en CI. | `.pre-commit-config.yaml` |
| [gitleaks](https://github.com/gitleaks/gitleaks) | Détection de secrets, sur les commits et sur tout l'historique. | `.gitleaks.toml` |
| [markdownlint](https://github.com/DavidAnson/markdownlint) | Lint Markdown. | `.markdownlint.json` |
| [yamllint](https://yamllint.readthedocs.io) | Lint YAML. | `.yamllint.yaml` |
| [ShellCheck](https://www.shellcheck.net) | Analyse des scripts shell. | — |
| [actionlint](https://github.com/rhysd/actionlint) | Syntaxe des workflows GitHub Actions. | — |
| [zizmor](https://docs.zizmor.sh) | Sécurité des workflows GitHub Actions. | — |
| [commitlint](https://commitlint.js.org) | Format des messages de commit. | `commitlint.config.cjs` |
| [Dependabot](https://docs.github.com/en/code-security/dependabot) | Mises à jour : actions, hooks, outillage et image Hugo. | `.github/dependabot.yml` |
| [OpenSSF Scorecard](https://scorecard.dev) | Note d'hygiène du dépôt, chaque semaine. | `.github/workflows/scorecard.yml` |
| [release-please](https://github.com/googleapis/release-please) | Changelog, tag et release. | `.release-please-config.json` |
