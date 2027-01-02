---
url: /aws/api_gateway/
aliases:
  - /aws/api_gateway.html
tags: [aws, api-gateway]
description: Exposer une API sur internet avec Amazon API Gateway et en restreindre l'accès.
title: Amazon API Gateway
menus: aws
---
# Amazon API Gateway

API Gateway permet d'exposer une API sur internet de manière sécurisée. Cet article montre comment l'utiliser devant une API existante, accessible en HTTPS, et comment en restreindre l'accès.

Il concerne les API de type **REST** : les certificats client et les clés d'API décrits ici n'existent pas pour les API de type HTTP.

## Certificat HTTPS de votre serveur

API Gateway n'accepte que les certificats émis par une [autorité qu'il reconnaît](https://docs.aws.amazon.com/apigateway/latest/developerguide/api-gateway-supported-certificate-authorities-for-http-endpoints.html). [Let's Encrypt](https://letsencrypt.org/) en fait partie.

Si le certificat n'est pas accepté, les appels à API Gateway renvoient cette erreur :

````json
{"message": "Internal server error"}
````

## Réserver votre serveur à API Gateway

Votre serveur est exposé sur internet. Un certificat client lui permet de vérifier que les appels viennent bien d'API Gateway ([documentation](https://docs.aws.amazon.com/apigateway/latest/developerguide/getting-started-client-side-ssl-authentication.html)) :

1. Créer un certificat client dans API Gateway.
2. Associer ce certificat à l'étape de déploiement (_stage_).
3. Configurer votre serveur pour n'accepter que ce certificat.

Avec Apache, copier le certificat sur le serveur, ici dans `/etc/apache2/ssl/apigateway.pem`, puis ajouter à la configuration :

````
SSLVerifyClient require
SSLVerifyDepth 1
SSLCACertificateFile /etc/apache2/ssl/apigateway.pem
````

Ce certificat expire au bout de 365 jours : il faut prévoir son renouvellement.

## Utiliser votre nom de domaine

API Gateway peut répondre sur [votre propre nom de domaine](https://docs.aws.amazon.com/apigateway/latest/developerguide/how-to-custom-domains.html). Il faut un certificat pour ce domaine dans AWS Certificate Manager, et pouvoir ajouter un CNAME dans votre DNS.

Dans la suite des exemples, le domaine est `api.exemple.com`.

## Restreindre l'accès à l'API

### Signature des requêtes

Choisir l'autorisation `AWS_IAM` dans les paramètres de la méthode. Les clients doivent alors signer leurs requêtes avec la [signature v4 d'AWS](https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_sigv.html).

Le rôle ou l'utilisateur IAM du client doit avoir ce droit, ici limité aux appels `GET` de l'étape `prod` :

````json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": "execute-api:Invoke",
      "Resource": "arn:aws:execute-api:eu-west-1:ID_COMPTE:ID_API/prod/GET/*"
    }
  ]
}
````

Exemple en PHP, avec le SDK AWS (`composer require aws/aws-sdk-php`) :

````php
<?php

require_once 'vendor/autoload.php';

use Aws\Credentials\CredentialProvider;
use Aws\Signature\SignatureV4;
use GuzzleHttp\Client;
use GuzzleHttp\Psr7\Request;

// Cherche les identifiants dans l'environnement, le profil AWS ou le rôle du serveur.
$provider = CredentialProvider::defaultProvider();
$credentials = $provider()->wait();

$request = new Request('GET', 'https://api.exemple.com/prod/2');
$signature = new SignatureV4('execute-api', 'eu-west-1');

$response = (new Client())->send($signature->signRequest($request, $credentials));
echo $response->getBody();
````

Ne jamais écrire les clés d'accès dans le code.

### Clé d'API

Une clé d'API identifie un client, pour suivre et limiter sa consommation avec un [plan d'utilisation](https://docs.aws.amazon.com/apigateway/latest/developerguide/api-gateway-api-usage-plans.html).

**Elle ne suffit pas à protéger une API** : AWS déconseille de s'en servir comme authentification. Il faut la combiner avec la signature des requêtes, Amazon Cognito ou un _Lambda authorizer_.

Pour l'activer, cocher _API key required_ dans les paramètres de la méthode, puis associer la clé à un plan d'utilisation. Les clients transmettent la clé dans cet en-tête :

````
x-api-key: CLE_GENEREE
````
