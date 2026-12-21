# 3G Instant Text

Prototype de mod Gen1Recomp qui révèle immédiatement les textes de dialogue.

## Compatibilité visée

1. **Pokémon Rubis et Saphir** : prototype actuel sur la branche `Experimental`.
2. **Pokémon Émeraude** : à étudier après les essais sur Rubis et Saphir.
3. Rouge Feu et Vert Feuille ne sont pas inclus dans le périmètre actuel.

## Comment fonctionne le prototype

Le moteur utilise deux chemins de texte différents pour Rubis et Saphir :

- Le gestionnaire commun `src/ui/game3/message.lua` expose `Message.skipReveal()`. Le prototype l'utilise pour révéler les pages du dialogue standard.
- Le texte natif à défilement automatique passe par `src/ui/game3/rs/field_auto_scroll_message.lua`. Le prototype intercepte son cycle d'impression et supprime uniquement les délais entre caractères.

Les commandes de pause et d'attente du texte sont conservées. Les changements de page et les choix restent gérés par le moteur.

## Limite technique

Il n'existe pas actuellement de hook public spécifique au cycle d'impression du texte Rubis/Saphir. Le prototype utilise donc la permission `engine_internals` et enveloppe des fonctions internes du moteur.

Cela permet d'explorer la solution sans modifier le dépôt principal, mais ce n'est pas une intégration stable de l'API publique. Une évolution du moteur pourrait nécessiter une adaptation du mod.

## État

- [x] Analyse des deux chemins d'impression.
- [x] Premier prototype Lua ajouté.
- [ ] Validation du chargement du manifeste dans Gen1Recomp.
- [ ] Essais en jeu sur Rubis.
- [ ] Essais en jeu sur Saphir.
- [ ] Vérification des pauses, des pages multiples et des dialogues à choix.
- [ ] Étude de la compatibilité Émeraude.

**Le prototype n'a pas encore été testé en jeu.** Ne pas le considérer comme une version stable.
