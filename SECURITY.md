# Politique de sécurité

## Signaler une vulnérabilité

Ne créez pas d'issue publique. Écrivez à
**[contact@adire.eu.com](mailto:contact@adire.eu.com)** en précisant :

- la description de la vulnérabilité ;
- les étapes pour la reproduire ;
- l'impact potentiel ;
- une proposition de correctif, si vous en avez une.

## Mesures en place

- [Gitleaks](https://github.com/gitleaks/gitleaks) cherche les secrets à chaque
  commit, à chaque PR et chaque semaine.
- Le déploiement se connecte à AWS par rôle IAM (OIDC), sans clé stockée.
- Les actions GitHub et l'image Hugo sont épinglées, et mises à jour par
  Dependabot.
