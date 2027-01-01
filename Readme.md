# Site wiki.adire.eu.com

![Build Status](https://github.com/fauguste/wiki.adire.eu.com/workflows/Wiki%20Adire%20Site/badge.svg)

[![FOSSA Status](https://app.fossa.io/api/projects/git%2Bgithub.com%2Ffauguste%2Fwiki.adire.eu.com.svg?type=shield)](https://app.fossa.io/projects/git%2Bgithub.com%2Ffauguste%2Fwiki.adire.eu.com?ref=badge_shield)

## Prérequis

[Hugo](https://gohugo.io/installation/) 0.174 ou plus récent, ou Docker.

## Lancer un serveur local
````
hugo server
````

Ou avec Docker (http://localhost:4000) :
````
docker compose up
````

## Ajouter une page

Créer un fichier Markdown dans `content/`. L'entête `url` fixe son adresse et `menus` le menu où elle apparaît (`aws`, `git`, `ubuntu` ou `solr`).

## Déploiement

Publier une release GitHub construit le site et le publie sur S3 et CloudFront.

GitHub Actions se connecte à AWS avec le rôle IAM `github-deploy-wiki-adire` (OIDC), sans clé d'accès.
Lancé à la main, le workflow « Deploy Wiki Adire Site » fait une simulation, sauf si « Publier réellement » est coché.

## License
[![FOSSA Status](https://app.fossa.io/api/projects/git%2Bgithub.com%2Ffauguste%2Fwiki.adire.eu.com.svg?type=large)](https://app.fossa.io/projects/git%2Bgithub.com%2Ffauguste%2Fwiki.adire.eu.com?ref=badge_large)
