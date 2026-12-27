# simple-offline-password-generator

Générateur de mot de passe hors ligne pour Linux, écrit en Bash.
Simple, rapide, et respecte la méthode KISS.

## Fonctionnalités

- Longueur configurable (16 caractères par défaut)
- Alphabet complet : minuscules, majuscules, chiffres (0-9)
- Caractères spéciaux configurables avec champ prérempli (défaut : `+/*-=$@!?~#|`)
- Couleurs sobres et messages de statut
- Génération d'un autre mot de passe à la demande
- Réutilisation rapide de la longueur et des caractères spéciaux aux générations suivantes
- Aléa cryptographiquement sûr (`/dev/urandom`)
- 100 % hors ligne

## Utilisation

```bash
chmod +x password-generator.sh
./password-generator.sh
```

Le script vous demandera :
1. Longueur par défaut : 16 — `o` ou Entrée pour la conserver, `N` pour saisir une nouvelle longueur
2. Utiliser les caractères spéciaux par défaut ? (`o` ou Entrée = oui, `N` = non) ; si `N`, le champ prérempli avec `+/*-=$@!?~#|` est modifiable avant validation
3. Si vous souhaitez générer un autre mot de passe (`o` ou Entrée = oui, `n` = non)

Aux générations suivantes, les confirmations **`(o/Entrée = oui, n = non)`** permettent de réutiliser la longueur et les caractères spéciaux du mot de passe précédent. Répondez `n` pour saisir de nouvelles valeurs.

## Copier le mot de passe

Le script copie automatiquement le mot de passe si un outil de presse-papiers est disponible :
- **Wayland** (`XDG_SESSION_TYPE=wayland`) : `wl-copy`
- **X11** (`XDG_SESSION_TYPE=x11`) : `xclip` ou `xsel`

Sinon, sélectionnez le mot de passe à la souris puis :
- **Linux** : `Ctrl+Shift+C`
- **macOS** : `Cmd+C`

## Prérequis

- Bash
- `head`, `tr` (outils standards Linux)
- `/dev/urandom`
- Pour la copie automatique : `wl-clipboard` sous Wayland, ou `xclip`/`xsel` sous X11
