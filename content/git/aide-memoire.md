---
url: /git/aide-memoire/
aliases:
  - /git/basics/
  - /git/branch/
  - /git/merge/
  - /git/rebase/
  - /git/basics.html
  - /git/rebase.html
tags: [git]
description: Les commandes Git utiles et faciles à oublier.
title: "Git : aide-mémoire"
menus: git
---
# Git : aide-mémoire

Cet article liste les commandes Git faciles à oublier. Pour une documentation complète, voir le livre [Pro Git](https://git-scm.com/book/fr/v2).

Dans les exemples, la branche principale s'appelle `master`. Remplacez-la par `main` si besoin.

## Dépôt

Cloner un dépôt :

````
git clone https://github.com/ORGANISATION/DEPOT.git
````

Changer l'adresse du dépôt distant, par exemple si le projet change de propriétaire :

````
git remote set-url origin https://github.com/ORGANISATION/DEPOT.git
````

## Commit

Enregistrer les modifications d'un fichier, puis les envoyer au serveur :

````
git commit NOM_DU_FICHIER
git push
````

## Branches

### Créer une branche

````
git switch -c NOM_DE_BRANCHE
git push -u origin NOM_DE_BRANCHE
````

### Mettre à jour une branche depuis master

````
git switch master
git pull
git switch NOM_DE_BRANCHE
git merge master
````

### Supprimer une branche locale

````
git branch -d NOM_DE_BRANCHE
````

L'option `-d` refuse de supprimer une branche qui n'est pas fusionnée. L'option `-D` force la suppression : les commits qui n'existent que sur cette branche sont alors perdus.

### Supprimer toutes les branches locales déjà fusionnées

````
git switch master
git branch --merged master | grep -vE '^[*+]|^ *master$' | xargs -n 1 git branch -d
````

Les branches fusionnées par « squash » ne sont pas détectées : il faut les supprimer une par une.

## Regrouper plusieurs commits

Le dernier chiffre correspond au nombre de commits à retravailler :

````
git rebase -i HEAD~4
````

Git ouvre la liste des commits, le plus ancien en haut. Remplacer `pick` par l'action voulue, par exemple `squash` pour fusionner un commit avec le précédent.

En cas de conflit, corriger les fichiers, puis :

````
git add NOM_DU_FICHIER
git rebase --continue
````

Pour tout annuler et revenir à l'état de départ : `git rebase --abort`.

Le rebase réécrit l'historique. Si la branche est déjà sur le serveur, il faut forcer l'envoi :

````
git push --force-with-lease origin NOM_DE_BRANCHE
````

Contrairement à `--force`, l'option `--force-with-lease` refuse l'envoi si quelqu'un a poussé des commits que vous n'avez pas encore récupérés. Ne jamais réécrire l'historique d'une branche partagée comme `master`.

## Tags

Créer un tag, puis l'envoyer au serveur :

````
git tag -a NOM_DU_TAG -m "COMMENTAIRE"
git push origin NOM_DU_TAG
````

Supprimer un tag en local, puis sur le serveur :

````
git tag -d NOM_DU_TAG
git push origin --delete tag NOM_DU_TAG
````
