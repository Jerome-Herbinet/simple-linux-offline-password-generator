# simple-offline-password-generator

Générateur de mot de passe hors ligne pour Linux, écrit en Bash.
Simple, rapide, et respecte la méthode KISS.

## Fonctionnalités

- Longueur configurable (50 caractères par défaut)
- Alphabet complet : minuscules, majuscules, chiffres (0-9)
- Caractères spéciaux configurables (défaut : `+/*-=$@!?~#|`)
- Aléa cryptographiquement sûr (`/dev/urandom`)
- 100 % hors ligne

## Utilisation

```bash
chmod +x password-generator.sh
./password-generator.sh
```

Le script vous demandera :
1. La longueur du mot de passe (Entrée pour 50 caractères)
2. Si vous souhaitez modifier les caractères spéciaux (défaut : `+/*-=$@!?~#|`)

## Copier le mot de passe

Après génération, sélectionnez le mot de passe à la souris puis :
- **Linux** : `Ctrl+Shift+C`
- **macOS** : `Cmd+C`

## Prérequis

- Bash
- `head`, `tr` (outils standards Linux)
- `/dev/urandom`
