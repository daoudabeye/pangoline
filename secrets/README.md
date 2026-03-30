# Secrets

Ce répertoire ne doit contenir **aucune donnée sensible en clair** dans le dépôt Git.

## Stratégies supportées

### 1. Kubernetes Secret manuel

- adapté au développement rapide ou aux environnements isolés;
- créé hors Git avec `kubectl create secret`;
- référencé par `auth.existingSecretName` côté Newt.

### 2. Sealed Secrets

- recommandé pour GitOps simple;
- le secret est chiffré dans Git;
- déchiffrement automatique par le contrôleur dans le cluster.

### 3. External Secrets

- recommandé pour production avec backend externe;
- secrets stockés dans Vault, AWS Secrets Manager, Azure Key Vault, etc.;
- synchronisation vers Kubernetes via `ExternalSecret`.

## Clés attendues pour Newt

- `PANGOLIN_ENDPOINT`
- `NEWT_ID`
- `NEWT_SECRET`

## Exemple de Secret Kubernetes

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: pangoline-newt-cluster-services
  namespace: clustemgnt
type: Opaque
stringData:
  PANGOLIN_ENDPOINT: https://pangoline.cloudyapp.net
  NEWT_ID: replace-me
  NEWT_SECRET: replace-me
```
