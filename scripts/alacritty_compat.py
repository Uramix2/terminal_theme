#!/usr/bin/env python3
"""Adapte la config Alacritty (format TOML récent) à la version installée.

Usage : alacritty_compat.py <alacritty.toml du dépôt> <dossier ~/.config/alacritty> <home> <version>

  - Alacritty >= 0.14 : alacritty.toml tel quel.
  - Alacritty 0.13    : alacritty.toml, mais avec [shell] au lieu de [terminal]
                        et sans [general] (ces sections n'existaient pas encore).
  - Alacritty < 0.13  : (Debian 12 = 0.11) le TOML n'est PAS lu du tout, il faut
                        un alacritty.yml. On l'écrit en JSON, qui est du YAML
                        valide : pas besoin du module PyYAML.
"""
import json
import sys
import tomllib          # lecture TOML, inclus dans Python >= 3.11 (Debian 12 : 3.11)
from pathlib import Path


def parse_version(text: str) -> tuple[int, int]:
    """'0.11.0' ou 'alacritty 0.11.0 (abc)' -> (0, 11)."""
    for token in text.split():
        parts = token.split('.')
        if len(parts) >= 2 and parts[0].isdigit() and parts[1].isdigit():
            return int(parts[0]), int(parts[1])
    return (0, 99)      # version illisible : on suppose une version récente


def to_legacy(cfg: dict) -> dict:
    """Ramène la structure 0.14+ à celle attendue par 0.11–0.13."""
    cfg = json.loads(json.dumps(cfg))           # copie profonde
    general = cfg.pop('general', {})
    if 'live_config_reload' in general:
        cfg['live_config_reload'] = general['live_config_reload']
    terminal = cfg.pop('terminal', {})
    if 'shell' in terminal:
        cfg['shell'] = terminal['shell']        # avant 0.14 : shell à la racine
    window = cfg.get('window', {})
    window.pop('blur', None)                    # option apparue en 0.14
    return cfg


def to_yaml_011(cfg: dict) -> dict:
    """Ajustements supplémentaires pour le vieux format YAML (0.11/0.12)."""
    cfg = to_legacy(cfg)
    window = cfg.get('window', {})
    if 'decorations' in window:
        window['decorations'] = str(window['decorations']).lower()   # "None" -> "none"
    return cfg


def main() -> None:
    if len(sys.argv) != 5:
        raise SystemExit(__doc__)
    source, dest_dir, home, version_text = sys.argv[1:]
    text = Path(source).read_text(encoding='utf-8').replace('@HOME@', home)
    cfg = tomllib.loads(text)
    dest = Path(dest_dir)
    dest.mkdir(parents=True, exist_ok=True)
    major, minor = parse_version(version_text)

    if (major, minor) >= (0, 14):
        (dest / 'alacritty.toml').write_text(text, encoding='utf-8')
        print('[+] alacritty.toml (format actuel)')
        return

    if (major, minor) == (0, 13):
        # 0.13 lit le TOML mais avec l'ancienne structure : on réécrit le TOML à la main
        legacy = to_legacy(cfg)
        lines = []
        for key in ('live_config_reload',):
            if key in legacy:
                lines.append(f'{key} = {json.dumps(legacy.pop(key))}')
        def emit(table: dict, prefix: str) -> None:
            simple = {k: v for k, v in table.items() if not isinstance(v, dict)}
            nested = {k: v for k, v in table.items() if isinstance(v, dict)}
            if simple:
                lines.append(f'\n[{prefix}]')
                for k, v in simple.items():
                    lines.append(f'{k} = {toml_value(v)}')
            for k, v in nested.items():
                emit(v, f'{prefix}.{k}')
        for section, table in legacy.items():
            emit(table, section)
        (dest / 'alacritty.toml').write_text('\n'.join(lines) + '\n', encoding='utf-8')
        print('[+] alacritty.toml (format 0.13)')
        return

    # 0.11 / 0.12 : YAML obligatoire. On retire un éventuel .toml pour éviter la confusion.
    data = to_yaml_011(cfg)
    header = ('# Généré par install.sh (Uramix) pour Alacritty < 0.13, qui ne lit pas le TOML.\n'
              '# Écrit en JSON, ce qui est du YAML valide. Source : alacritty/alacritty.toml\n')
    (dest / 'alacritty.yml').write_text(header + json.dumps(data, indent=2, ensure_ascii=False) + '\n',
                                        encoding='utf-8')
    toml_file = dest / 'alacritty.toml'
    if toml_file.exists():
        toml_file.unlink()
    print(f'[+] alacritty.yml (Alacritty {major}.{minor} ne lit pas le TOML)')


def toml_value(v) -> str:
    """Valeur Python -> TOML (chaînes, nombres, booléens, listes, tables en ligne)."""
    if isinstance(v, bool):
        return 'true' if v else 'false'
    if isinstance(v, (int, float)):
        return repr(v)
    if isinstance(v, str):
        return json.dumps(v, ensure_ascii=False)
    if isinstance(v, list):
        return '[' + ', '.join(toml_value(x) for x in v) + ']'
    if isinstance(v, dict):
        return '{ ' + ', '.join(f'{k} = {toml_value(x)}' for k, x in v.items()) + ' }'
    raise TypeError(type(v))


if __name__ == '__main__':
    main()
