# 3G Instant Text

Mod en cours de développement pour afficher immédiatement les textes de dialogue de la troisième génération.

## Périmètre

1. **Pokémon Rubis et Saphir** : première cible.
2. **Pokémon Émeraude** : compatibilité à étudier après validation sur Rubis/Saphir.

Rouge Feu et Vert Feuille ne font pas partie du premier périmètre.

## État de l'étude

Le moteur Gen1Recomp sépare au moins deux chemins d'affichage :

- Le gestionnaire commun `src/ui/game3/message.lua` possède `Message.skipReveal()`, qui termine immédiatement la révélation de la page courante.
- Rubis/Saphir possèdent un chemin natif distinct pour les fenêtres de texte à défilement automatique : `src/ui/game3/rs/field_auto_scroll_message.lua`. Ce chemin utilise son propre état d'impression et sa propre fonction `tick()`. Il n'est pas affecté par `Message.skipReveal()`.

Le code des scripts contient également un traitement de l'opcode `messageinstant` dans `src/core/game3/scripting/ops_rse.lua`, qui appelle `Message.skipReveal()`. L'opcode `messageautoscroll` est traité séparément dans `ops_a.lua`; le code actuel applique explicitement le mode auto-scroll à Émeraude.

## Stratégie

- Identifier un point d'extension public et stable de l'API des mods qui permet d'agir sur le cycle d'impression des textes.
- Traiter le chemin Rubis/Saphir sans contourner les commandes de contrôle du texte ni les callbacks de fin.
- Préserver les pauses explicites, les attentes de validation, les changements de page et les dialogues à choix.
- Tester ensuite le chemin commun d'Émeraude.

## Important

Ce dépôt contient pour l'instant le dossier de recherche et le plan de travail, pas encore un mod fonctionnel. Aucun hook public adapté n'a été confirmé à ce stade. Le code du mod ne sera ajouté qu'après identification de ce point d'extension, afin d'éviter de publier un mod qui se charge mais n'a aucun effet.
