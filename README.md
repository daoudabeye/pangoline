# Pangoline Helmfile Stack

Architecture de déploiement **Helmfile** pour **Pangolin** et **Newt** basée sur les charts Helm officiels **Fossorial**.

## Objectif

- Déployer Pangolin comme plan de contrôle central.
- Déployer un ou plusieurs sites Newt pour exposer :
  - des services Kubernetes dans le cluster ;
  - des services/applications situés sur d’autres VMs du LAN.
- Centraliser les releases via Helmfile.
- Garder une configuration modulaire, lisible et adaptée à plusieurs environnements.

## Hypothèses importantes

- Repo Helm officiel : `fossorial https://charts.fossorial.io`.
- Les clés exactes du chart Pangolin doivent être **vérifiées** avec la documentation officielle avant mise en production.
- Le chart Newt officiel expose bien une liste `newtInstances` avec les champs observés dans la documentation publique.
- Les secrets sensibles ne sont **pas** stockés dans ce dépôt.

## Arborescence

```text
.
├── README.md
├── .gitignore
├── helmfile.yaml
├── helmfiles/
│   ├── pangolin.yaml
│   └── newt.yaml
├── values/
│   ├── common.yaml
│   ├── pangolin/
│   │   └── common.yaml
│   └── newt/
│       └── common.yaml
├── environments/
│   ├── dev/
│   │   └── values.yaml
│   ├── staging/
│   │   └── values.yaml
│   └── prod/
│       └── values.yaml
├── secrets/
│   └── README.md
├── templates/
│   └── README.md
├── scripts/
│   └── README.md
└── docs/
    └── README.md
```

## Flux d’architecture

### Pangolin

Pangolin sert de plan de contrôle et d’interface d’administration. Il centralise l’authentification, la gestion des sites, le routage et l’exposition des ressources.

### Newt

Newt agit comme **connecteur de site**. Chaque instance Newt se connecte au point de contrôle Pangolin via :

- `PANGOLIN_ENDPOINT`
- `NEWT_ID`
- `NEWT_SECRET`

Le chart officiel supporte une liste d’instances `newtInstances`, ce qui permet de séparer proprement :

- un site Newt pour les services du cluster ;
- un autre site Newt pour un segment LAN distinct ;
- d’autres sites si nécessaire.

### DNS

- Un enregistrement wildcard `*.pangoline.cloudyapp.net` est recommandé.
- Le domaine racine peut aussi pointer vers Pangolin.
- En production, le DNS doit être stabilisé avant l’installation des certificats.

### Ingress et TLS

- Un Ingress Controller doit être présent dans le cluster.
- `cert-manager` est recommandé pour automatiser les certificats.
- Les hôtes, annotations TLS et secrets sont gérés par environnement.

### Secrets

Stratégie recommandée :

1. **Développement rapide** : Kubernetes Secret manuel hors Git.
2. **Production GitOps** : Sealed Secrets ou External Secrets.
3. **Séparation stricte** : configuration non sensible dans `values/`, secrets dans `secrets/` ou un backend externe.

## Fichiers clés

### `helmfile.yaml`

Point d’entrée principal. Il déclare le repository Helm Fossorial, les environnements et l’ordre d’application des sous-Helmfiles.

### `helmfile.pangolin.yaml.gotmpl`

Point d’entrée isolé pour déployer uniquement Pangolin.

### `helmfile.newt.yaml.gotmpl`

Point d’entrée isolé pour déployer uniquement Newt une fois Pangolin opérationnel.

### `helmfiles/pangolin.yaml`

Release Pangolin. Les paramètres d’ingress, TLS, domaine et ressources sont injectés depuis l’environnement.

### `helmfiles/newt.yaml`

Release Newt. Le chart officiel gère plusieurs instances via `newtInstances`.

### `values/common.yaml`

Source de vérité commune pour le namespace, le domaine, les secrets, les versions de chart et les conventions de base.

### `values/pangolin/common.yaml`

Base chart Pangolin. Les valeurs exactes doivent être ajustées selon le schéma officiel si nécessaire.

### `values/newt/common.yaml`

Base chart Newt avec plusieurs instances prêtes pour le cluster et le LAN.

### `environments/*/values.yaml`

Overlays par environnement. Ils évitent la duplication inutile et rendent les écarts explicites.

## Commandes utiles

### Vérification

```bash
helmfile -e dev lint
helmfile -e dev diff
```

### Déploiement

```bash
# Pangolin seul
helmfile -f helmfile.pangolin.yaml.gotmpl -e prod sync

# Newt seul
helmfile -f helmfile.newt.yaml.gotmpl -e prod sync

# Stack complet (si tu veux tout appliquer d’un coup)
helmfile -e prod apply
```

### Destruction

```bash
helmfile -e prod destroy
```

### Debug Kubernetes

```bash
kubectl -n clustemgnt get all
kubectl -n clustemgnt get pods -o wide
kubectl -n clustemgnt describe pod -l app.kubernetes.io/name=pangolin
kubectl -n clustemgnt logs deploy/pangolin -f
kubectl -n clustemgnt get events --sort-by=.lastTimestamp
kubectl -n clustemgnt get networkpolicy
```

## Bonnes pratiques production

- Utiliser un DNS wildcard.
- Pinner les versions de chart après validation.
- Garder les certificats dans `cert-manager`.
- Appliquer `NetworkPolicy` par défaut.
- Définir requests/limits sur Pangolin et Newt.
- Activer des probes si le chart le permet.
- Prévoir rollback via `helmfile diff` + `helmfile apply`.
- Séparer davantage par namespace si l’architecture évolue.
- Préparer une migration GitOps vers Argo CD ou Flux si besoin.

## Point d’attention chart officiel

Certaines clés Pangolin sont supposées sur la base des conventions Helm courantes. Si le schéma officiel diffère, alignez les fichiers suivants sur la documentation du chart :

- `values/pangolin/common.yaml`
- `helmfiles/pangolin.yaml`

Le chart Newt est plus précisément documenté publiquement et la structure `newtInstances` est cohérente avec le schéma officiel observé.
