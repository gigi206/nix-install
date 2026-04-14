# nix-install

Script d'installation de [Nix](https://nixos.org/) **sans privilèges root**, via
[`nix-user-chroot`](https://github.com/nix-community/nix-user-chroot).

Utile sur les machines où `/nix` ne peut pas être monté au niveau système
(environnements d'entreprise, serveurs partagés, conteneurs restreints, etc.).

## Ce que fait le script

1. Vérifie que les *user namespaces* Linux non privilégiés sont disponibles
   (`unshare --user`).
2. Télécharge le binaire `nix-user-chroot` correspondant à l'architecture
   courante (`x86_64`, `aarch64`, `i686`) depuis les *releases* officielles de
   `nix-community/nix-user-chroot`.
3. Place le binaire dans un répertoire utilisateur (`$HOME/.local/bin` par
   défaut).
4. Installe Nix dans un répertoire utilisateur (`$HOME/.nix` par défaut) en
   utilisant `nix-user-chroot` pour simuler un montage sur `/nix`.

À la fin, vous pouvez entrer dans l'environnement Nix avec :

```bash
nix-user-chroot ~/.nix bash -l
```

## Prérequis

- Linux avec *user namespaces* non privilégiés activés
  (`kernel.unprivileged_userns_clone=1` sur la plupart des distributions).
- `curl` **ou** `wget`.
- `bash`.

## Installation

```bash
curl -fsSL https://raw.githubusercontent.com/gigi206/nix-install/main/install-nix.sh | bash
```

Ou en clonant :

```bash
git clone https://github.com/gigi206/nix-install.git
cd nix-install
./install-nix.sh
```

## Variables d'environnement

Toutes sont optionnelles — le script fonctionne avec les valeurs par défaut.

| Variable                    | Défaut                 | Description                                                                                   |
| --------------------------- | ---------------------- | --------------------------------------------------------------------------------------------- |
| `NIX_DIR`                   | `$HOME/.nix`           | Répertoire d'installation de Nix. Sera monté comme `/nix` à l'intérieur de `nix-user-chroot`. |
| `NIX_USER_CHROOT_BIN_DIR`   | `$HOME/.local/bin`     | Répertoire où est déposé le binaire `nix-user-chroot`.                                        |
| `NIX_USER_CHROOT_VERSION`   | Dernière *release*     | Version de `nix-user-chroot` à installer (ex. `1.2.2`).                                       |

### Exemple

```bash
NIX_DIR=$HOME/nix-store \
NIX_USER_CHROOT_BIN_DIR=$HOME/bin \
NIX_USER_CHROOT_VERSION=1.2.2 \
  ./install-nix.sh
```

## Licence

MIT
