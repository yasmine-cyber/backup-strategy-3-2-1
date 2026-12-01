# Projet 08 — Sauvegarde 3-2-1 vers le cloud

## Membres

- Hour Soussou
- Yassmine Ben Hamed

## Objectif

Mise en œuvre d'une stratégie de sauvegarde 3-2-1 pour protéger les données de CCDAD-Corp.

## Architecture

Le projet utilise trois copies :

### Copie 1 — ZFS

- ZFS Mirror
- Snapshots
- Sauvegarde PostgreSQL avec pg_dump
- Automatisation avec systemd

### Copie 2 — Restic

- Chiffrement
- Déduplication
- Sauvegardes versionnées
- Restauration

### Copie 3 — Amazon S3

- Amazon S3
- Terraform
- Versioning
- Chiffrement SSE-S3
- Blocage de l'accès public

## Structure du dépôt

```text
projet-08-sauvegarde-321/
├── README.md
├── .gitignore
├── scripts/
│   └── backup_zfs.sh
├── systemd/
│   ├── backup-zfs.service
│   └── backup-zfs.timer
└── terraform/
    └── main.tf
