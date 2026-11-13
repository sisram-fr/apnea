# Publier Apnea sur le Connect IQ Store

## Contenu de ce dossier
| Fichier | Usage |
|---|---|
| `listing_en.md` / `listing_fr.md` / `listing_it.md` | Titre, description, nouveautés, mots-clés à copier-coller |
| `icons/store_icon_500.png` | **Icône Store** (500×500, sRGB) |
| `icons/device_icon_128_color.png` | Icône du store sur la montre — écrans AMOLED (128×128) |
| `icons/device_icon_128_mip.png` | Icône du store sur la montre — écrans MIP (palette 64 couleurs) |
| `icons/store_icon_1024.png` | Version haute définition (site, réseaux) |
| `store_images/<langue>/*.png` | **Captures** 500×500 prêtes à téléverser (Mk3i AMOLED + fēnix 7 MIP) |
| `store_images/<langue>/hero_1440x720.png` | Bannière / visuel promo avec les 4 styles |
| `screenshots/<langue>/*.png` | Captures brutes, résolution native de l'écran, fond transparent |

## Étapes
1. **Compiler le paquet de publication** (build normal, PAS le build démo) :
   ```sh
   monkeyc -e -f monkey.jungle -o bin/Apnea.iq -y ~/.garmin/developer_key.der -r
   ```
   `demo.jungle` sert uniquement aux captures (valeurs fixes, heure 10:09) — ne jamais le publier.
2. Se connecter sur https://apps.garmin.com/developer avec le compte Garmin qui publiera.
3. **Upload an App** › choisir `bin/Apnea.iq` › type *Watch Face*. Le Store vérifie le binaire.
4. Une fois le binaire validé : titre, description (anglais par défaut, puis traductions FR / IT si le formulaire les propose), icône 500×500, captures, catégorie.
5. Version : `1.0.0` · Notes de version : section *What's new* des fiches.
6. Soumettre. La validation par Garmin prend en général quelques jours.

## À garder précieusement
- `~/.garmin/developer_key.der` : **la même clé est obligatoire pour chaque mise à jour**. Sans elle, il faudra publier une nouvelle application. À sauvegarder hors du PC.
- L'identifiant d'application dans `manifest.xml` (`7d0cbed0…`) : ne pas le changer.

## Mise à jour plus tard
Modifier le code › recompiler `bin/Apnea.iq` avec la même clé › *Upload new version* sur la fiche existante.

## Marques
Ne pas utiliser « Garmin », « Descent » ou « fēnix » dans le nom de l'app. Les citer dans la liste de compatibilité est normal.
