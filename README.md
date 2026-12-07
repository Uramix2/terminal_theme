# Uramix — One Dark pour le terminal et VS Code

Ma configuration portable pour **Debian / Kali** (Debian 12, 13 et dérivées).

- **Alacritty** : palette One Dark, JetBrains Mono Nerd Font, fenêtre sans bordure et transparente sur le fond d'écran.
- **tmux** : lancé automatiquement par Alacritty, barre d'état bleue, panneaux, souris, aide intégrée (`t aide`).
- **Zsh** : Oh My Zsh, prompt Uramix (badge arrondi + λ), autosuggestions, coloration syntaxique, double Échap pour `sudo`.
- **VS Code** : thème Atom One Dark, Material Icon Theme, Error Lens, JetBrains Mono, terminal intégré en Zsh, fond assombri sous le code.
- Vim, bat, fastfetch, git-delta, htop et Obsidian au même thème.

| Terminal | VS Code |
| --- | --- |
| ![Fond terminal](assets/images/terminal.jpg) | ![Fond VS Code](assets/images/vscode.png) |

## Installer

```sh
sudo apt install git
git clone https://github.com/Uramix2/terminal_theme.git
cd terminal_theme
./install.sh
```

Lancer le script **avec son utilisateur normal**, sans `sudo` devant : il demande le mot de passe seulement pour apt, `chsh` et le fond de VS Code.

Ensuite :

1. fermer **toutes** les fenêtres Alacritty puis en rouvrir une (`tmux kill-server` si une ancienne session reste affichée) ;
2. fermer complètement VS Code puis le relancer ;
3. se déconnecter / reconnecter une fois pour que Zsh devienne le shell par défaut.

L'installeur s'adapte à la version d'Alacritty : Debian 12 fournit la 0.11, qui ne lit que `alacritty.yml` (généré automatiquement), les versions récentes lisent `alacritty.toml`. VS Code est pris en charge en paquet .deb, Snap ou Flatpak. Une vérification s'affiche à la fin de l'installation.

Tes réglages Zsh personnels vont dans `~/.zshrc.local` (jamais écrasé). Dans VS Code, tes réglages existants sont conservés : seuls ceux du thème sont ajoutés ou remplacés.

## Options

```sh
./install.sh --no-packages     # ne pas utiliser apt
./install.sh --skip-vscode     # terminal uniquement
./install.sh --skip-wallpaper  # ne toucher ni au fond du bureau ni à VS Code
./install.sh --no-chsh         # garder le shell de connexion actuel
```

## Fond d'écran

Alacritty ne sait pas afficher d'image dans sa fenêtre. L'installeur met donc `terminal.jpg` en fond du bureau (GNOME, KDE ou XFCE) et Alacritty est transparent (`opacity = 0.85` dans `~/.config/alacritty/alacritty.toml`, ou `alacritty.yml` sur Debian 12). Baisser la valeur pour voir davantage l'image.

Le fond de VS Code modifie un fichier CSS de l'application. **Après une mise à jour de VS Code**, le réappliquer avec :

```sh
uramix-vscode-wallpaper            # réappliquer
uramix-vscode-wallpaper --remove   # retirer
```

Ce fond n'est pas possible avec VS Code en Flatpak/Snap (fichiers de l'application en lecture seule) ; le reste du thème s'applique.

## Commandes et raccourcis

| Action | Commande / touche |
| --- | --- |
| Nouvelle session / retrouver les sessions | `t` ou `t nom` |
| Panneau à droite / dessous | `droite` / `bas` |
| Grille de panneaux | `grille` ou `grille 6` |
| Aide tmux | `t aide` ou `Ctrl-b`, puis `?` |
| Naviguer entre panneaux | `Alt-h/j/k/l` |
| Nouveau panneau à droite / dessous | `Ctrl-b`, puis `v` / `-` |
| Recherche historique / fichier / dossier | `Ctrl-R` / `Ctrl-T` / `Alt-C` |
| Ajouter ou retirer `sudo` | `Échap`, `Échap` |
| Créer un dossier et y entrer | `mkcd chemin` |
| Liste détaillée / arbre | `ll` / `lt` |

## Désinstaller

Chaque installation sauvegarde les fichiers remplacés dans `~/.config/backup-uramix-<date>/`.

```sh
./uninstall.sh                                   # revient à l'état d'avant la 1re installation
./uninstall.sh ~/.config/backup-uramix-<date>    # sauvegarde précise
```

## Fichiers inclus

Les archives Oh My Zsh, zsh-autosuggestions et zsh-syntax-highlighting (dossier `vendor/`) sont figées avec leurs licences ; versions et empreintes dans [`vendor/sources.json`](vendor/sources.json). La CI installe réellement le thème sous Debian 12 et 13 et vérifie Zsh, tmux, Alacritty et la police.
