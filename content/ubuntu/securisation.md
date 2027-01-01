---
url: /ubuntu/securisation.html
tags: [ubuntu, securite, apache]
description: Les réglages de base pour sécuriser un serveur Ubuntu et Apache.
title: Sécurisation
menus: ubuntu
---
# Sécuriser un serveur Ubuntu

Cet article liste les réglages de base pour sécuriser un serveur Ubuntu LTS (24.04 ou 26.04) et son serveur web Apache.

## Accès SSH

L'accès au serveur **doit** se faire par clé SSH, jamais par mot de passe. Chaque personne a sa propre clé. La clé privée **ne doit pas** être partagée et **doit** être protégée par une phrase secrète.

### Créer une clé

Sous Linux, macOS et Windows 10 ou plus récent :

````
ssh-keygen -t ed25519 -C "prenom@poste"
````

La commande crée deux fichiers. Il faut garder `id_ed25519`, la clé privée, et transmettre à l'administrateur le contenu de `id_ed25519.pub`, la clé publique. Il l'ajoute au fichier `~/.ssh/authorized_keys` de l'utilisateur concerné.

Avec PuTTY, l'outil [PuTTYgen](https://www.chiark.greenend.org.uk/~sgtatham/putty/latest.html) fait la même chose. Choisir le type EdDSA, remplir le commentaire et la phrase secrète, puis enregistrer la clé privée. La clé publique est le texte affiché en haut de la fenêtre :

<img src="/images/puttygen-1.png" class="img-fluid" alt="Fenêtre de PuTTYgen avec le commentaire et la phrase secrète à remplir">

### Interdire les mots de passe

Créer le fichier `/etc/ssh/sshd_config.d/00-securite.conf` :

````
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin no
````

OpenSSH retient la première valeur lue : le préfixe `00-` fait passer ce fichier avant les autres, comme celui que cloud-init peut créer.

Vérifier la configuration, puis redémarrer le service :

````
sudo sshd -t
sudo systemctl restart ssh
````

Garder la session ouverte et tester la connexion par clé depuis un autre terminal, pour ne pas se retrouver enfermé dehors.

## Mises à jour de sécurité

Le paquet `unattended-upgrades`, installé par défaut, applique chaque jour les [correctifs de sécurité d'Ubuntu](https://ubuntu.com/security/notices) ([documentation](https://ubuntu.com/server/docs/how-to/software/automatic-updates/)).

Certains correctifs, comme ceux du noyau, ne prennent effet qu'après un redémarrage. Pour redémarrer automatiquement quand c'est nécessaire, et supprimer les anciens noyaux, créer le fichier `/etc/apt/apt.conf.d/52unattended-upgrades-local` :

````
Unattended-Upgrade::Automatic-Reboot "true";
Unattended-Upgrade::Automatic-Reboot-Time "04:00";
Unattended-Upgrade::Remove-Unused-Kernel-Packages "true";
````

Pour vérifier sans rien installer :

````
sudo unattended-upgrade --dry-run --debug
````

Les dépôts ajoutés à la main ne sont pas concernés : il faut les déclarer ou les mettre à jour soi-même.

## Fail2ban

[Fail2ban](https://github.com/fail2ban/fail2ban) bannit pendant un temps donné les adresses IP qui multiplient les échecs de connexion :

````
sudo apt install fail2ban
````

Créer le fichier `/etc/fail2ban/jail.d/sshd.local` :

````
[sshd]
enabled = true
maxretry = 5
findtime = 10m
bantime = 1h
ignoreip = 127.0.0.1/8 ::1
````

Ajouter vos adresses IP de confiance à `ignoreip`. Redémarrer ensuite le service et vérifier son état :

````
sudo systemctl restart fail2ban
sudo fail2ban-client status sshd
````

D'autres filtres sont disponibles dans `/etc/fail2ban/filter.d`. Il est aussi possible d'écrire un filtre pour votre application, à condition qu'elle écrive les échecs de connexion dans ses logs.

## Heure du serveur

Une heure juste est nécessaire pour les certificats et les logs. Ubuntu la synchronise par défaut. Pour le vérifier :

````
timedatectl
````

## Apache

Créer le fichier `/etc/apache2/conf-available/zz-securite.conf` avec les réglages ci-dessous. Le préfixe `zz-` le fait lire en dernier, pour qu'il l'emporte sur les fichiers fournis par Ubuntu.

````
# Ne pas afficher la version du serveur
ServerTokens Prod
ServerSignature Off
TraceEnable Off

# Pages d'erreur personnalisées, à créer à la racine du site
ErrorDocument 403 /error.html
ErrorDocument 404 /error.html
ErrorDocument 500 /error.html

# Ne pas lister le contenu des répertoires
<Directory /var/www/>
    Options -Indexes
</Directory>

# HTTPS : TLS 1.2 et 1.3 uniquement
SSLProtocol -all +TLSv1.2 +TLSv1.3
SSLCipherSuite ECDHE-ECDSA-AES128-GCM-SHA256:ECDHE-RSA-AES128-GCM-SHA256:ECDHE-ECDSA-AES256-GCM-SHA384:ECDHE-RSA-AES256-GCM-SHA384:ECDHE-ECDSA-CHACHA20-POLY1305:ECDHE-RSA-CHACHA20-POLY1305
SSLHonorCipherOrder off

# Interdire l'affichage du site dans une iframe d'un autre site (clickjacking)
Header always set Content-Security-Policy "frame-ancestors 'self'"
Header always set X-Frame-Options "SAMEORIGIN"

# Empêcher le navigateur de deviner le type des fichiers
Header always set X-Content-Type-Options "nosniff"
````

Puis l'activer :

````
sudo a2enmod ssl headers
sudo a2enconf zz-securite
sudo apache2ctl configtest
sudo systemctl restart apache2
````

Le [générateur de Mozilla](https://ssl-config.mozilla.org/) donne des réglages TLS à jour. Un réglage présent dans un `VirtualHost` l'emporte sur ce fichier : vérifier aussi la configuration de chaque site, surtout si elle a été créée par Certbot.

Si l'application envoie déjà un en-tête `Content-Security-Policy`, y ajouter `frame-ancestors` plutôt que d'en envoyer un second.

## Outils de contrôle

- [Lynis](https://cisofy.com/lynis/) : audit de la configuration du serveur.
- [Nmap](https://nmap.org/) : ports visibles depuis l'extérieur.
- [OpenVAS](https://www.openvas.org/) : recherche de vulnérabilités connues.

Ne lancer ces outils que sur des serveurs dont vous avez la charge.
