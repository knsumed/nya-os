# Nya OS

Un système léger, simple et fait pour travailler, avec le look de TempleOS
(blanc, bleu, cyan, jaune, doubles cadres). Basé sur Debian 13, 64 bits,
démarre en BIOS et UEFI, prêt pour Ventoy.

## Télécharger

L'ISO est dans les [Releases](https://github.com/knsumed/nya-os/releases/latest).
Copie-la sur une clé Ventoy, démarre dessus, puis choisis **Try** (essayer
sans rien écrire sur le PC) ou **Install** (installer sur le disque).
Session d'essai : utilisateur `nya`, mot de passe `live`.

## Ce qu'il y a dedans

| Dans la barre | Programme |
|---|---|
| Terminal | xfce4-terminal + commandes simples : `help`, `list`, `copy`, `move`, `delete`, `open` |
| Notes | `nya-notes` : Markdown avec aperçu, dans `~/Notes` |
| Calc | Galculator |
| Web | Firefox ESR |
| Calendar | `nya-calendar` : jour, semaine, mois, rappels à l'écran |
| Docs / Sheets | AbiWord / Gnumeric (`tmp install libreoffice` pour la suite complète) |
| Archive | Xarchiver + zip/unzip |
| Player | Parole |
| Packages | `nya-packages`, ou `tmp install <nom>` dans le terminal |

Wi-Fi (NetworkManager), Bluetooth (Blueman), son (PipeWire), mises à jour
automatiques, installeur Calamares. Fond d'écran : `wallpaper image.jpg`
ou clic droit sur le bureau.

## Construire l'ISO

Sur un PC Linux (Debian, Ubuntu…), avec internet et 15 Go libres :

```sh
git clone https://github.com/knsumed/nya-os
cd nya-os
sudo ./build.sh
```

L'ISO arrive dans `out/` avec son fichier `.sha256`.

## Où est quoi

- `auto/config` : options de construction (live-build)
- `config/package-lists/` : la liste des programmes
- `config/includes.chroot/` : fichiers copiés dans le système (thème, réglages, outils Nya)
- `config/hooks/normal/` : réglages faits pendant la construction
- `tools/` : génèrent le thème des fenêtres et la barre du haut
- `website/` : le site
