---
url: /aws/hugo_cloudfront_s3/
aliases:
  - /aws/website_jekyll_cloudfront_s3/
tags: [hugo, cloudfront, s3, github-actions]
description: Publier un site statique Hugo sur S3 et CloudFront avec GitHub Actions, sans clé d'accès AWS.
title: Hugo, S3 et CloudFront
menus: aws
---
# Héberger un site statique avec Hugo, S3 et CloudFront

[Hugo](https://gohugo.io/) transforme des fichiers Markdown en site web statique. Cet article décrit comment héberger ce site sur AWS :

1. Une release GitHub déclenche GitHub Actions, qui construit le site.
2. GitHub Actions copie les fichiers dans un bucket S3 privé.
3. CloudFront lit le bucket et sert le site en HTTPS.

Dans les exemples, il faut remplacer `BUCKET`, `ID_COMPTE`, `ID_DISTRIBUTION`, `ORGANISATION` et `DEPOT` par vos valeurs.

## Créer le bucket S3

Créer un bucket en gardant les options par défaut : l'accès public reste bloqué. Il ne faut pas activer l'hébergement de site web statique, car seul CloudFront doit lire le bucket.

## Créer la distribution CloudFront

Prérequis : un certificat valide pour le domaine dans AWS Certificate Manager, **dans la région `us-east-1`**, la seule que CloudFront sait utiliser.

Créer une distribution avec les caractéristiques suivantes :

- Origine : le bucket S3, avec un contrôle d'accès à l'origine (_Origin access control_, OAC).
- _Viewer protocol policy_ : Redirect HTTP to HTTPS.
- _Alternate domain names_ : le nom de domaine du site.
- _Custom SSL certificate_ : le certificat du domaine.

### Autoriser CloudFront à lire le bucket

Ajouter cette stratégie au bucket ([documentation](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/private-content-restricting-access-to-s3.html)) :

````json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "AllowCloudFrontServicePrincipalReadOnly",
      "Effect": "Allow",
      "Principal": { "Service": "cloudfront.amazonaws.com" },
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::BUCKET/*",
      "Condition": {
        "StringEquals": {
          "AWS:SourceArn": "arn:aws:cloudfront::ID_COMPTE:distribution/ID_DISTRIBUTION"
        }
      }
    }
  ]
}
````

### Servir les adresses sans index.html

Avec un bucket privé, S3 ne sait pas que `/article/` correspond au fichier `/article/index.html`. Une fonction CloudFront, associée à l'événement _Viewer request_, complète l'adresse :

````js
function handler(event) {
  var request = event.request;
  if (request.uri.endsWith('/')) {
    request.uri += 'index.html';
  } else if (!request.uri.split('/').pop().includes('.')) {
    request.uri += '/index.html';
  }
  return request;
}
````

### Page d'erreur

S3 répond 403, et non 404, quand un fichier manque dans un bucket que CloudFront ne peut pas lister. Il faut donc ajouter une réponse d'erreur personnalisée : pour le code 403, renvoyer `/404.html` avec le code 404.

### DNS

Pour un sous-domaine, ajouter cet enregistrement :

````
www.exemple.com. CNAME XXXXXXXXXXX.cloudfront.net.
````

Pour un domaine sans préfixe (`exemple.com`), un CNAME est impossible : utiliser un enregistrement alias dans Route 53.

## Autoriser GitHub Actions à publier

GitHub Actions peut prendre un rôle IAM grâce à OIDC. Il n'y a alors aucune clé d'accès à stocker ni à renouveler.

Dans IAM, ajouter le fournisseur d'identité `https://token.actions.githubusercontent.com` avec l'audience `sts.amazonaws.com`, puis créer un rôle avec cette relation d'approbation :

````json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::ID_COMPTE:oidc-provider/token.actions.githubusercontent.com"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "token.actions.githubusercontent.com:aud": "sts.amazonaws.com"
        },
        "StringLike": {
          "token.actions.githubusercontent.com:sub": "repo:ORGANISATION/DEPOT:ref:refs/tags/*"
        }
      }
    }
  ]
}
````

La condition sur `sub` est indispensable : elle réserve le rôle aux tags de votre dépôt. Pour un dépôt créé après le 15 juillet 2026, `sub` contient aussi des identifiants numériques, sous la forme `repo:ORGANISATION@123456/DEPOT@456789:…` ([documentation](https://docs.github.com/en/actions/how-tos/secure-your-work/security-harden-deployments/oidc-in-aws)).

Le rôle n'a besoin que de ces droits :

````json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": "s3:ListBucket",
      "Resource": "arn:aws:s3:::BUCKET"
    },
    {
      "Effect": "Allow",
      "Action": ["s3:PutObject", "s3:DeleteObject"],
      "Resource": "arn:aws:s3:::BUCKET/*"
    },
    {
      "Effect": "Allow",
      "Action": "cloudfront:CreateInvalidation",
      "Resource": "arn:aws:cloudfront::ID_COMPTE:distribution/ID_DISTRIBUTION"
    }
  ]
}
````

## Publier le site

Le fichier `.github/workflows/deploy.yml` publie le site à chaque release :

````yaml
name: Deploy

on:
  release:
    types: [published]

permissions:
  contents: read

jobs:
  deploy:
    runs-on: ubuntu-latest
    permissions:
      contents: read
      id-token: write # jeton OIDC pour prendre le rôle AWS
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          persist-credentials: false

      - name: Build
        run: >-
          docker run --rm --user "$(id -u):$(id -g)" -v "$PWD:/project"
          ghcr.io/gohugoio/hugo:v0.174.0 build --panicOnWarning

      - uses: aws-actions/configure-aws-credentials@789683517d297d8e6dae7a179e3ab5483a61a739 # v6.3.3
        with:
          role-to-assume: arn:aws:iam::ID_COMPTE:role/NOM_DU_ROLE
          aws-region: eu-west-1

      - name: Publication
        run: |
          aws s3 sync public s3://BUCKET --delete
          aws cloudfront create-invalidation \
            --distribution-id ID_DISTRIBUTION --paths "/*"
````

L'option `--delete` supprime du bucket les fichiers absents du site construit : le bucket ne doit rien contenir d'autre. Pour vérifier sans rien modifier, ajouter `--dryrun` à la commande `aws s3 sync`.

Un exemple complet est disponible dans le [dépôt de ce site](https://github.com/fauguste/wiki.adire.eu.com).
