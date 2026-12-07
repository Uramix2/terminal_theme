#!/usr/bin/env python3
"""Fusionne les réglages du thème Uramix dans le settings.json de VS Code.

Usage : merge_vscode_settings.py <theme.json> <settings.json de l'utilisateur>

- Les réglages perso déjà présents (extensions, langages…) sont conservés.
- Les clés du thème remplacent celles qui existent déjà.
- VS Code accepte des commentaires et des virgules finales (JSONC) :
  on les retire proprement avant de lire le fichier.
"""
import json
import sys
from pathlib import Path


def strip_jsonc(text: str) -> str:
    """Retire les commentaires // et /* */ sans toucher aux chaînes ("http://...")."""
    out = []
    i, n = 0, len(text)
    in_string = False
    while i < n:
        ch = text[i]
        if in_string:
            out.append(ch)
            if ch == '\\' and i + 1 < n:      # caractère échappé : on le recopie tel quel
                out.append(text[i + 1])
                i += 2
                continue
            if ch == '"':
                in_string = False
            i += 1
        elif ch == '"':
            in_string = True
            out.append(ch)
            i += 1
        elif text.startswith('//', i):        # commentaire jusqu'à la fin de ligne
            while i < n and text[i] != '\n':
                i += 1
        elif text.startswith('/*', i):        # commentaire bloc
            end = text.find('*/', i + 2)
            i = n if end == -1 else end + 2
        else:
            out.append(ch)
            i += 1
    return ''.join(out)


def remove_trailing_commas(text: str) -> str:
    """Supprime les virgules juste avant } ou ] (hors chaînes)."""
    out = []
    in_string = False
    i = 0
    while i < len(text):
        ch = text[i]
        if in_string:
            out.append(ch)
            if ch == '\\' and i + 1 < len(text):
                out.append(text[i + 1])
                i += 2
                continue
            if ch == '"':
                in_string = False
        elif ch == '"':
            in_string = True
            out.append(ch)
        elif ch == ',':
            # On regarde le prochain caractère non blanc
            j = i + 1
            while j < len(text) and text[j] in ' \t\r\n':
                j += 1
            if j < len(text) and text[j] in '}]':
                i += 1
                continue                      # virgule finale : ignorée
            out.append(ch)
        else:
            out.append(ch)
        i += 1
    return ''.join(out)


def load_settings(path: Path) -> dict:
    """Lit un settings.json (JSONC) ; renvoie {} s'il est absent ou vide."""
    if not path.exists():
        return {}
    text = path.read_text(encoding='utf-8').strip()
    if not text:
        return {}
    data = json.loads(remove_trailing_commas(strip_jsonc(text)))
    if not isinstance(data, dict):
        raise SystemExit(f'{path} ne contient pas un objet JSON.')
    return data


def main() -> None:
    if len(sys.argv) != 3:
        raise SystemExit(__doc__)
    theme_path, user_path = Path(sys.argv[1]), Path(sys.argv[2])
    theme = json.loads(theme_path.read_text(encoding='utf-8'))
    try:
        settings = load_settings(user_path)
    except json.JSONDecodeError as exc:
        # Fichier illisible : on ne prend aucun risque, on part du thème seul
        # (l'original est déjà sauvegardé par install.sh).
        print(f'[!] settings.json illisible ({exc}) : remplacé par celui du thème.', file=sys.stderr)
        settings = {}
    settings.update(theme)                    # le thème est prioritaire
    user_path.parent.mkdir(parents=True, exist_ok=True)
    user_path.write_text(json.dumps(settings, indent=4, ensure_ascii=False) + '\n', encoding='utf-8')
    print(f'[+] {len(theme)} réglages du thème appliqués dans {user_path}')


if __name__ == '__main__':
    main()
