---
url: /solr/documents-enfant-et-parent/
aliases:
  - /solr/documents-enfant-et-parent.html
tags: [solr]
description: Gestion des documents enfants et parents dans Solr.
title: Documents enfant et parent
menus: solr
---
# Documents enfant et parent dans Solr

[Solr](https://solr.apache.org/) permet de gérer des documents enfants et parents. C'est pratique pour modéliser des listes de documents.

La documentation de Solr décrit [l'indexation](https://solr.apache.org/guide/solr/latest/indexing-guide/indexing-nested-documents.html) et [la recherche](https://solr.apache.org/guide/solr/latest/query-guide/block-join-query-parser.html) de ces documents.

## Déclaration des champs

Solr n'ajoute pas automatiquement au schéma les champs utilisés seulement par les enfants. Il faut donc les déclarer, ici pour une collection nommée `COLLECTION` :

````
curl -H 'Content-Type: application/json' http://localhost:8983/solr/COLLECTION/schema -d '{
  "add-field": [
    {"name": "title", "type": "text_general"},
    {"name": "comments", "type": "text_general"},
    {"name": "content_type", "type": "string"}
  ]
}'
````

## Création d'un document

Les enfants se déclarent dans un champ du parent, ici `enfants`, qui contient une balise `doc` par enfant :

````
<add>
  <doc>
    <field name="id">parent1</field>
    <field name="title">parent 1</field>
    <field name="content_type">parentDocument</field>
    <field name="enfants">
      <doc>
        <field name="id">enfant1</field>
        <field name="comments">enfant multiple 1</field>
        <field name="content_type">childDocument</field>
      </doc>
      <doc>
        <field name="id">enfant2</field>
        <field name="comments">enfant multiple 2</field>
        <field name="content_type">childDocument</field>
      </doc>
    </field>
  </doc>
  <doc>
    <field name="id">parent2</field>
    <field name="title">parent 2</field>
    <field name="content_type">parentDocument</field>
    <field name="enfants">
      <doc>
        <field name="id">enfant3</field>
        <field name="comments">enfant unique</field>
        <field name="content_type">childDocument</field>
      </doc>
    </field>
  </doc>
</add>
````

Chaque document, enfant compris, doit avoir un identifiant unique dans toute la collection.

## Recherche sur les parents

Cette requête retourne les parents dont un enfant contient « unique » dans le champ `comments` :

````
{!parent which="content_type:parentDocument"}comments:unique
````

Cette requête retourne les parents dont un enfant contient « enfant » dans le champ `comments` :

````
{!parent which="content_type:parentDocument"}comments:enfant
````
