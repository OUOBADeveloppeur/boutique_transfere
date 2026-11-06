# FasoTransfert — Gestion Dépôts & Retraits Mobile Money (MOOV • Orange • Telecel)

Solution complète en deux volets complémentaires pour la gestion réelle d'un réseau de kiosques Mobile Money :

1. **Application Mobile Terrain (Flutter — dossier `lib/`)** : dédiée aux **gérants et agents de guichet** sur téléphone (Dépôt/Retrait rapide, auto-détection préfixe Orange/Moov/Telecel, reconnaissance des clients fidèles, double suivi Caisse Espèces + Flotte UV, capture CNIB, composition automatique USSD, pointage de fin de service et synchronisation).
2. **Portail Web d'Administration (Web Desktop/Responsive — dossier `admin_web/`)** : dédié au **propriétaire / superviseur** sur navigateur ordinateur ou tablette.

---

## 1. Lancer l'Interface Web d'Administration (`admin_web/`)

### Option A — Avec serveur de synchronisation mobile (recommandé)
```bash
node admin_web/server.js
```
Puis ouvrez **http://localhost:3000** dans votre navigateur.
- Identifiants par défaut : `admin@fasotransfert.bf` / `admin123`
- Point de synchronisation mobile actif sur : `POST http://<IP_DU_PC>:3000/api/mobile-sync`

### Option B — Ouverture instantanée sans serveur
Ouvrez simplement `admin_web/index.html` dans Chrome, Edge ou Firefox (persistance locale automatique via `localStorage`).

---

## 2. Lancer l'Application Mobile Guichet (Flutter)

```bash
flutter pub get
flutter run
```
Comptes pré-configurés pour test immédiat sur l'écran d'accueil mobile :
- **Aminata Sawadogo** (`agent@kiosque.bf` / `agent`)
- **Issouf Ouédraogo** (`admin@kiosque.bf` / `admin`)
