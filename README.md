# 🛒 n8n OrderFlow — Système d'Automatisation Intelligent des Commandes e-Commerce

> **Projet de Fin d'Études (PFA) — Groupe de 3 étudiants**
> Automatisation complète du cycle commande → validation → exécution grâce à n8n local, Supabase, Ollama et WhatsApp.

---

## 📌 Table des matières

1. [Présentation du projet](#1-présentation-du-projet)
2. [Problématique](#2-problématique)
3. [Solution proposée](#3-solution-proposée)
4. [Architecture technique](#4-architecture-technique)
5. [Stack technologique](#5-stack-technologique)
6. [Structure du dépôt](#6-structure-du-dépôt)
7. [Modules fonctionnels](#7-modules-fonctionnels)
8. [Répartition des tâches](#8-répartition-des-tâches)
9. [Planning (8 semaines)](#9-planning-8-semaines)
10. [Schéma de la base de données](#10-schéma-de-la-base-de-données)
11. [Workflows n8n](#11-workflows-n8n)
12. [Scénarios de démonstration](#12-scénarios-de-démonstration)
13. [Installation & lancement](#13-installation--lancement)
14. [Conventions et bonnes pratiques](#14-conventions-et-bonnes-pratiques)
15. [Livrables attendus](#15-livrables-attendus)

---

## 1. Présentation du projet

**n8n OrderFlow** est un système d'automatisation intelligent qui orchestre tout le cycle de vie d'une commande e-commerce :

```
Commande client → Validation → Vérification stock → Paiement → Livraison → Notification
```

Le système est piloté par **n8n** (auto-hébergé en local), connecté à une base de données **Supabase**, enrichi d'une intelligence artificielle locale via **Ollama** pour la détection de fraude, et envoie des alertes en temps réel via **WhatsApp**.

---

## 2. Problématique

Dans un site e-commerce, le traitement manuel des commandes génère :

| Problème | Impact |
|---|---|
| Retards de validation | Mauvaise expérience client, perte de ventes |
| Erreurs humaines | Mauvais statut, oubli de confirmation |
| Risque de fraude | Paiements non confirmés, adresses incohérentes |
| Ruptures de stock | Sur-vente, insatisfaction client |
| Manque de traçabilité | Impossible de savoir où en est une commande |
| Communication client faible | Confirmations tardives, absence de suivi |
| Surcharge équipe | Tâches répétitives pour support, logistique, comptabilité |

---

## 3. Solution proposée

Un système orchestré par **n8n** qui :
- Reçoit les commandes via webhook
- Applique des règles métier automatiques
- Utilise **Ollama** (IA locale) pour scorer le risque de fraude
- Met à jour le stock en temps réel dans **Supabase**
- Envoie des confirmations par email et alertes via **WhatsApp**
- Génère les factures et bons de livraison automatiquement
- Offre un dashboard admin avec suivi en temps réel

---

## 4. Architecture technique

```
┌─────────────────┐        ┌──────────────────────────────────┐        ┌────────────────────┐
│   SITE CLIENT   │        │          n8n (local)             │        │  SERVICES EXTERNES │
│                 │        │                                  │        │                    │
│  - Catalogue    │──────▶ │  Workflow 1 : Réception          │──────▶ │  WhatsApp API      │
│  - Panier       │        │  Workflow 2 : Anti-fraude Ollama │        │  Email / SMTP      │
│  - Commande     │        │  Workflow 3 : Stock              │        │  Stripe/PayDunya   │
│  - Suivi statut │◀────── │  Workflow 4 : Paiement          │        │  API Transporteur  │
└─────────────────┘        │  Workflow 5 : Notifications      │        └────────────────────┘
                           │  Workflow 6 : Livraison          │
┌─────────────────┐        └──────────────┬───────────────────┘
│ DASHBOARD ADMIN │                       │
│                 │◀──────────────────────┤
│  - Commandes    │                       │
│  - Stock        │        ┌──────────────▼───────────────────┐
│  - Fraude       │        │         SUPABASE (DB)            │
│  - Stats        │◀────── │                                  │
└─────────────────┘        │  tables: orders, products,       │
                           │  stock, customers, logs          │
                           └──────────────────────────────────┘
```

---

## 5. Stack technologique

### Infrastructure & Automatisation
| Outil | Rôle | Version recommandée |
|---|---|---|
| **n8n** | Orchestration des workflows (auto-hébergé) | ≥ 1.x (local) |
| **Ollama** | IA locale pour scoring de fraude | Dernière stable |
| **Supabase** | Base de données PostgreSQL + Auth + Realtime | Cloud free tier |

### Frontend
| Outil | Rôle |
|---|---|
| **HTML / CSS / JavaScript** | Site client (commandes) |
| **React** ou **HTML** | Dashboard admin |
| **Supabase JS Client** | Connexion temps réel à la DB |

### Notifications & Paiement
| Outil | Rôle |
|---|---|
| **WhatsApp Business API** | Alertes équipe et client |
| **Stripe** ou **PayDunya** | Paiement en ligne |
| **SMTP / SendGrid** | Emails transactionnels |

### Développement & Collaboration
| Outil | Rôle |
|---|---|
| **Git / GitHub** | Versioning et collaboration |
| **Postman** | Test des webhooks n8n |
| **Docker** (optionnel) | Containerisation n8n local |

---

## 6. Structure du dépôt

```
n8n-orderflow/
│
├── README.md                        ← Ce fichier
│
├── site-client/                     ← ÉTUDIANT A
│   ├── index.html                   # Page d'accueil / catalogue
│   ├── cart.html                    # Panier
│   ├── checkout.html                # Formulaire commande
│   ├── order-tracking.html          # Suivi de commande
│   ├── assets/
│   │   ├── css/
│   │   └── js/
│   │       ├── api.js               # Appels webhook n8n
│   │       └── supabase-client.js   # Connexion Supabase
│   └── docs/
│       └── guide-utilisateur.md
│
├── dashboard-admin/                 ← ÉTUDIANT B
│   ├── index.html                   # Login admin
│   ├── orders.html                  # Liste des commandes
│   ├── order-detail.html            # Détail commande
│   ├── stock.html                   # Gestion stock
│   ├── stats.html                   # Statistiques
│   ├── assets/
│   │   ├── css/
│   │   └── js/
│   │       ├── realtime.js          # Supabase Realtime
│   │       └── charts.js            # Graphiques stats
│   └── docs/
│       └── guide-admin.md
│
├── database/                        ← ÉTUDIANT B
│   ├── schema.sql                   # Schéma complet Supabase
│   ├── seed.sql                     # Données de test
│   ├── rls-policies.sql             # Politiques de sécurité
│   └── ERD.md                       # Diagramme entité-relation
│
├── workflows-n8n/                   ← Laila ait ali
│   ├── 01-reception-commande.json
│   ├── 02-anti-fraude-ollama.json
│   ├── 03-verification-stock.json
│   ├── 04-confirmation-paiement.json
│   ├── 05-notifications.json
│   ├── 06-livraison-facturation.json
│   └── docs/
│       ├── guide-workflows.md
│       └── prompts-ollama.md
│
├── docs/                            ← COMMUN
│   ├── cahier-des-charges.md
│   ├── contrat-interface.md         # Format JSON des échanges
│   └── scenarios-demo.md
│
└── .env.example                     # Variables d'environnement (modèle)
```

---

## 7. Modules fonctionnels

### Module 1 — Réception de commande
- Le site client envoie les données via `POST` au webhook n8n
- n8n parse le JSON, valide les champs obligatoires
- INSERT dans la table `orders` avec statut `pending`
- Déclenchement automatique du module de validation

### Module 2 — Validation & Anti-fraude (Ollama)
- Règles métier : montant > seuil, première adresse, pays à risque
- Appel HTTP à **Ollama** avec prompt de scoring (0–100)
- Score < 30 → validation automatique
- Score 30–70 → validation manuelle (alerte WhatsApp admin)
- Score > 70 → rejet automatique + email client

### Module 3 — Gestion du stock
- Avant toute validation : `GET stock` pour chaque article commandé
- Stock suffisant → continuer le flux
- Stock insuffisant → statut `out_of_stock`, email client, alerte équipe

### Module 4 — Confirmation de paiement
- Écoute webhook Stripe/PayDunya
- Paiement confirmé → statut `paid` → déclenche préparation
- Paiement échoué → statut `payment_failed` → email client

### Module 5 — Notifications
- Email client : confirmation commande, statut, facture
- WhatsApp équipe : nouvelle commande, alerte fraude, rupture stock
- Templates personnalisés pour chaque événement

### Module 6 — Livraison & Facturation
- Appel API transporteur → récupération numéro de suivi
- Génération facture PDF
- Envoi automatique par email
- UPDATE `tracking_number` dans Supabase

---

## 8. Répartition des tâches

### 👤 Étudiant A — Frontend & Expérience client

**Domaine** : Site client visible par les acheteurs

#### Tâches
- [ ] Créer la maquette des pages (catalogue, panier, commande, suivi)
- [ ] Développer `site-client/index.html` — catalogue produits
- [ ] Développer `site-client/cart.html` — panier interactif
- [ ] Développer `site-client/checkout.html` — formulaire de commande avec validation
- [ ] Implémenter `api.js` — appel `fetch POST` vers webhook n8n
- [ ] Développer `site-client/order-tracking.html` — suivi statut en temps réel (Supabase Realtime)
- [ ] Intégrer le module de paiement (Stripe.js ou redirect PayDunya)
- [ ] Rendre toutes les pages responsives (mobile-first)
- [ ] Gérer les états d'erreur (webhook indisponible, paiement refusé)
- [ ] Rédiger `docs/guide-utilisateur.md`

#### Livrables
- `site-client/` complet et fonctionnel
- Guide utilisateur
- Format JSON de commande documenté dans `docs/contrat-interface.md`

---

### 👤 Étudiant B — Dashboard Admin & Base de données

**Domaine** : Couche données et interface de pilotage

#### Tâches
- [ ] Concevoir le schéma ERD (entités : orders, products, stock, customers, logs)
- [ ] Écrire et exécuter `database/schema.sql` dans Supabase
- [ ] Créer `database/seed.sql` avec données de démonstration
- [ ] Écrire `database/rls-policies.sql` — sécurité Row Level Security
- [ ] Développer `dashboard-admin/index.html` — authentification admin
- [ ] Développer `dashboard-admin/orders.html` — liste commandes avec filtres (statut, date, client)
- [ ] Développer `dashboard-admin/order-detail.html` — vue détaillée avec boutons d'action manuelle
- [ ] Développer `dashboard-admin/stock.html` — gestion et mise à jour du stock
- [ ] Implémenter `realtime.js` — mise à jour live via Supabase Realtime
- [ ] Développer `dashboard-admin/stats.html` — CA, taux fraude, temps moyen traitement
- [ ] Rédiger `database/ERD.md` avec diagramme
- [ ] Rédiger `docs/guide-admin.md`

#### Livrables
- Schéma Supabase opérationnel avec données de test
- `dashboard-admin/` complet et connecté
- Documentation technique DB

---

### 👤 Laila ait ali — Workflows n8n & Intelligence Artificielle

**Domaine** : Cœur du système d'automatisation

#### Tâches
- [ ] Installer et configurer n8n en local (Docker ou npm)
- [ ] Installer et configurer Ollama avec un modèle adapté (ex: `mistral`, `llama3`)
- [ ] **Workflow 1** : Réception commande (webhook → parse → INSERT Supabase → trigger)
- [ ] **Workflow 2** : Anti-fraude (règles JS + appel Ollama HTTP → décision → branchement)
- [ ] **Workflow 3** : Vérification stock (GET Supabase → condition → deux branches)
- [ ] **Workflow 4** : Paiement (écoute webhook Stripe → UPDATE statut → trigger livraison)
- [ ] **Workflow 5** : Notifications (WhatsApp Business API + SMTP email)
- [ ] **Workflow 6** : Livraison & facturation (API transporteur + génération PDF + email)
- [ ] Tester chaque workflow avec Postman (cas nominal + cas erreur)
- [ ] Exporter les workflows en JSON dans `workflows-n8n/`
- [ ] Rédiger `workflows-n8n/docs/guide-workflows.md`
- [ ] Documenter les prompts Ollama dans `workflows-n8n/docs/prompts-ollama.md`

#### Livrables
- 6 workflows n8n exportés en JSON et importables
- Guide des workflows avec schémas et cas d'erreur
- Prompts Ollama documentés et testés

---

## 9. Planning (8 semaines)

```
Semaine  1 │ A: Maquettes + structure HTML         B: Schéma DB + création Supabase     C: Install n8n + Ollama + test webhook
Semaine  2 │ A: Catalogue + panier                 B: Tables + seed data + RLS           C: Workflow 1 (réception) terminé
Semaine  3 │ A: Formulaire commande + appel webhook B: Dashboard liste commandes          C: Workflow 2 (anti-fraude Ollama)
Semaine  4 │ A: Intégration paiement               B: Dashboard détail + actions manuelles C: Workflow 3 (stock)
Semaine  5 │ A: Page suivi commande (Realtime)      B: Stats + stock management           C: Workflow 4 (paiement)
Semaine  6 │ A: Tests UI + responsive               B: Realtime + polish dashboard        C: Workflows 5 + 6 (notifs + livraison)
Semaine  7 │ Tests end-to-end ensemble — 3 scénarios de démo — corrections de bugs
Semaine  8 │ Rapport final + slides présentation + répétition démo
```

### Points de synchronisation obligatoires

| Quand | Quoi synchroniser |
|---|---|
| Fin semaine 1 | Format JSON commande (A↔C) + noms des tables (B↔A et B↔C) |
| Fin semaine 2 | URL webhook n8n (C → A) + schéma DB figé (B → tous) |
| Fin semaine 4 | Tests intégration partielle (A+B+C ensemble) |
| Fin semaine 6 | Scénario de démo complet de bout en bout |

---

## 10. Schéma de la base de données

### Tables principales

```sql
-- Clients
customers (
  id          UUID PRIMARY KEY,
  email       TEXT UNIQUE NOT NULL,
  name        TEXT,
  phone       TEXT,
  created_at  TIMESTAMPTZ DEFAULT now()
)

-- Produits
products (
  id          UUID PRIMARY KEY,
  name        TEXT NOT NULL,
  price       NUMERIC(10,2) NOT NULL,
  description TEXT,
  image_url   TEXT,
  created_at  TIMESTAMPTZ DEFAULT now()
)

-- Stock
stock (
  product_id  UUID REFERENCES products(id),
  quantity    INT NOT NULL DEFAULT 0,
  updated_at  TIMESTAMPTZ DEFAULT now(),
  PRIMARY KEY (product_id)
)

-- Commandes
orders (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_id     UUID REFERENCES customers(id),
  status          TEXT NOT NULL DEFAULT 'pending',
  -- statuts : pending | fraud_review | validated | out_of_stock
  --           paid | preparing | shipped | delivered | cancelled | payment_failed
  total_amount    NUMERIC(10,2),
  fraud_score     INT,            -- Score Ollama 0-100
  tracking_number TEXT,
  payment_ref     TEXT,
  notes           TEXT,
  created_at      TIMESTAMPTZ DEFAULT now(),
  updated_at      TIMESTAMPTZ DEFAULT now()
)

-- Lignes de commande
order_items (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id    UUID REFERENCES orders(id),
  product_id  UUID REFERENCES products(id),
  quantity    INT NOT NULL,
  unit_price  NUMERIC(10,2) NOT NULL
)

-- Logs des événements
logs (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id    UUID REFERENCES orders(id),
  event       TEXT NOT NULL,    -- ex: 'fraud_check', 'payment_confirmed', 'shipped'
  details     JSONB,
  created_at  TIMESTAMPTZ DEFAULT now()
)
```

---

## 11. Workflows n8n

### Format d'une commande entrante (contrat d'interface)

```json
{
  "customer": {
    "email": "client@example.com",
    "name": "Mohamed Alami",
    "phone": "+212600000000"
  },
  "items": [
    {
      "product_id": "uuid-produit-1",
      "quantity": 2,
      "unit_price": 150.00
    }
  ],
  "shipping_address": {
    "street": "123 Rue Hassan II",
    "city": "Casablanca",
    "country": "MA",
    "zip": "20000"
  },
  "payment_method": "stripe",
  "total_amount": 300.00
}
```

### Prompt Ollama anti-fraude (exemple)

```
Tu es un système de détection de fraude pour un e-commerce.
Analyse cette commande et retourne UNIQUEMENT un JSON avec un champ "score" (0-100)
et un champ "reasons" (liste des raisons).
0 = commande sûre, 100 = fraude certaine.

Commande : {commande_json}

Critères à évaluer :
- Montant anormalement élevé pour un premier achat
- Adresse de livraison différente du pays habituel du client
- Plusieurs commandes en peu de temps
- Informations client incomplètes
```

### Statuts de commande et transitions

```
pending
  ├── fraud_review   (score Ollama 30-70 → validation manuelle requise)
  ├── rejected       (score Ollama > 70)
  ├── out_of_stock   (stock insuffisant)
  └── validated
        └── paid
              └── preparing
                    └── shipped
                          └── delivered
```

---

## 12. Scénarios de démonstration

### Scénario 1 — Commande normale ✅
1. Client passe une commande standard
2. n8n reçoit le webhook → validation automatique (score < 30)
3. Stock décrémenté dans Supabase
4. Email de confirmation envoyé au client
5. Dashboard admin mis à jour en temps réel
6. Statut visible sur la page de suivi client

### Scénario 2 — Commande suspecte 🔍
1. Client passe une commande avec montant élevé (première commande)
2. Ollama retourne un score de fraude élevé (ex: 65)
3. Statut → `fraud_review`
4. Alerte WhatsApp envoyée à l'admin
5. Admin visualise la commande sur le dashboard
6. Admin valide ou rejette manuellement
7. Client reçoit un email selon la décision

### Scénario 3 — Rupture de stock 📦
1. Client commande un produit dont le stock est à 0
2. n8n détecte la rupture lors de la vérification
3. Statut → `out_of_stock`
4. Email automatique envoyé au client
5. Alerte WhatsApp à l'équipe logistique
6. Dashboard affiche l'alerte de rupture

---

## 13. Installation & lancement

### Prérequis
- Node.js ≥ 18
- Docker (optionnel, recommandé pour n8n)
- Compte Supabase (gratuit)
- Ollama installé localement

### 1. Cloner le dépôt
```bash
git clone https://github.com/votre-groupe/n8n-orderflow.git
cd n8n-orderflow
```

### 2. Lancer n8n en local
```bash
# Avec Docker (recommandé)
docker run -d --name n8n -p 5678:5678 \
  -v ~/.n8n:/home/node/.n8n \
  n8nio/n8n

# OU avec npm
npx n8n
```
Accès : http://localhost:5678

### 3. Configurer Supabase
```bash
# Copier le fichier d'environnement
cp .env.example .env

# Remplir les variables :
# SUPABASE_URL=https://xxx.supabase.co
# SUPABASE_ANON_KEY=xxx
# SUPABASE_SERVICE_KEY=xxx
```
Puis exécuter `database/schema.sql` dans l'éditeur SQL Supabase.

### 4. Installer Ollama et le modèle
```bash
# Installer Ollama : https://ollama.ai
ollama pull mistral
# Vérifier : ollama run mistral "Test"
```

### 5. Importer les workflows n8n
- Ouvrir n8n (http://localhost:5678)
- Menu → Import from file
- Importer chaque fichier `workflows-n8n/*.json`
- Configurer les credentials (Supabase URL, WhatsApp token, SMTP)

### 6. Lancer le site client
```bash
# Serveur statique simple
cd site-client
npx serve .
# Accès : http://localhost:3000
```

---

## 14. Conventions et bonnes pratiques

### Git
```bash
# Branches par étudiant
git checkout -b feature/etudiantA-checkout-form
git checkout -b feature/etudiantB-supabase-schema
git checkout -b feature/etudiantC-workflow-antifraud

# Commits conventionnels
feat: ajouter formulaire de commande
fix: corriger validation stock négatif
docs: mettre à jour guide workflows
```

### Nommage
- Variables JS : `camelCase`
- Tables Supabase : `snake_case`
- Fichiers : `kebab-case`
- Workflows n8n : `NN-nom-du-workflow.json` (ex: `02-anti-fraude-ollama.json`)

### Variables d'environnement
Ne jamais committer de clés API. Utiliser `.env` (dans `.gitignore`) et documenter dans `.env.example`.

---

## 15. Livrables attendus

### Pour la soutenance

---

#### 👤 Abdoune Khadija — Frontend & Expérience client

| # | Type | Livrable | Deadline | Statut |
|---|---|---|---|---|
| A1 | 🖥️ Tâche | Site client complet (catalogue, panier, checkout, suivi) | Semaine 6 | `[ ]` |
| A2 | 🖥️ Tâche | Page de suivi commande avec mise à jour temps réel (Supabase Realtime) | Semaine 5 | `[ ]` |
| A3 | 🖥️ Tâche | Intégration module de paiement (Stripe.js ou redirect PayDunya) | Semaine 4 | `[ ]` |
| A4 | 🖥️ Tâche | Responsive mobile + validation formulaires côté client | Semaine 6 | `[ ]` |
| A5 | 📄 Doc | Guide utilisateur (`docs/guide-utilisateur.md`) | Semaine 7 | `[ ]` |
| A6 | 🔄 Workflow | **WF-A : Suivi commande temps réel** — webhook statut → email client → Supabase update | Semaine 6 | `[ ]` |
| A7 | 📄 Rapport | **Chapitres rapport** : Contexte & problématique + Présentation du site client + Captures d'écran UI + Conclusion générale | Semaine 8 | `[ ]` |
| A8 | 🎤 Slides | **Slides** : Slides 1–5 (introduction, problème, solution, démo site client, bilan perso) | Semaine 8 | `[ ]` |

---

#### 👤 Iraoui Ibtissam — Base de données & Dashboard Admin

| # | Type | Livrable | Deadline | Statut |
|---|---|---|---|---|
| B1 | 🗄️ Tâche | Schéma Supabase complet (`schema.sql` + `seed.sql` + RLS) | Semaine 2 | `[ ]` |
| B2 | 🖥️ Tâche | Dashboard admin : liste commandes filtrables + détail + actions manuelles | Semaine 6 | `[ ]` |
| B3 | 🖥️ Tâche | Dashboard : gestion stock + statistiques (CA, fraudes, temps traitement) | Semaine 6 | `[ ]` |
| B4 | 🖥️ Tâche | Intégration Supabase Realtime pour mise à jour live du dashboard | Semaine 5 | `[ ]` |
| B5 | 📄 Doc | Guide admin + ERD base de données (`database/ERD.md`) | Semaine 7 | `[ ]` |
| B6 | 🔄 Workflow | **WF-B : Alerte stock critique** — cron horaire → check Supabase → email équipe *(sans WhatsApp)* | Semaine 6 | `[ ]` |
| B7 | 📄 Rapport | **Chapitres rapport** : Architecture base de données + ERD commenté + Présentation dashboard admin + Sécurité RLS | Semaine 8 | `[ ]` |
| B8 | 🎤 Slides | **Slides** : Slides 6–10 (architecture DB, schéma Supabase, dashboard démo, sécurité, bilan perso) | Semaine 8 | `[ ]` |

---

#### 👤 Laila ait ali — Intégration WhatsApp, Ollama & Workflows n8n

| # | Type | Livrable | Deadline | Statut |
|---|---|---|---|---|
| C1 | 🔄 Tâche | **WF-01** : Réception commande (webhook → parse → INSERT Supabase) | Semaine 2 | `[ ]` |
| C2 | 🔄 Tâche | **WF-02** : Anti-fraude Ollama (règles JS + scoring IA locale → décision auto) | Semaine 3 | `[ ]` |
| C3 | 🔄 Tâche | **WF-03** : Vérification stock (GET Supabase → branchement suffisant/rupture) | Semaine 3 | `[ ]` |
| C4 | 🔄 Tâche | **WF-04** : Confirmation paiement (webhook Stripe → UPDATE statut → trigger livraison) | Semaine 4 | `[ ]` |
| C5 | 🔄 Tâche | **WF-05** : Notifications WhatsApp + email (intégration WhatsApp Business API + SMTP) | Semaine 5 | `[ ]` |
| C6 | 🔄 Tâche | **WF-06** : Livraison & facturation (API transporteur + génération PDF + email) | Semaine 5 | `[ ]` |
| C7 | 🤖 Tâche | Configuration & tests Ollama local (modèle, prompts fraude, réponses JSON) | Semaine 3 | `[ ]` |
| C8 | 📱 Tâche | Intégration complète WhatsApp Business API dans n8n (credentials, templates messages) | Semaine 4 | `[ ]` |
| C9 | 📄 Doc | Documentation des 6 workflows + prompts Ollama testés (`workflows-n8n/docs/`) | Semaine 7 | `[ ]` |
| C10 | 🔄 Workflow | **WF-C : Rapport quotidien automatique** — cron 8h → stats Supabase → résumé Ollama → email admin | Semaine 6 | `[ ]` |
| C11 | 📄 Rapport | **Chapitres rapport** : Présentation n8n & automatisation + Intégration Ollama (IA locale) + Intégration WhatsApp + Description des 6 workflows + Tests & résultats | Semaine 8 | `[ ]` |
| C12 | 🎤 Slides | **Slides** : Slides 11–16 (n8n architecture, workflows démo, Ollama scoring, WhatsApp alertes, tests, bilan perso) | Semaine 8 | `[ ]` |

---

#### 👥 Groupe — Livrables communs

| # | Type | Livrable | Responsable | Deadline | Statut |
|---|---|---|---|---|---|
| G1 | 📄 Doc | Contrat d'interface JSON commande (`docs/contrat-interface.md`) | Tous | Semaine 1 | `[ ]` |
| G2 | 🧪 Test | Assemblage et tests end-to-end des 3 scénarios de démo | Tous | Semaine 7 | `[ ]` |
| G3 | 📄 Rapport | **Rapport final assemblé** (voir division ci-dessous) | Tous | Semaine 8 | `[ ]` |
| G4 | 🎤 Slides | **Présentation finale assemblée** (17 slides + page de garde) | Tous | Semaine 8 | `[ ]` |
| G5 | 🎤 Présent. | Démo live des 3 scénarios (commande normale, fraude, rupture stock) | Tous | Semaine 8 | `[ ]` |

---

### 📝 Division du rapport PFA

Le rapport est réparti équitablement entre les 3 membres. Chacun rédige ses chapitres en autonomie, puis le groupe assemble et uniformise la mise en forme en semaine 8.

#### Structure du rapport (exemple 40–60 pages)

| Chapitre | Contenu | Rédacteur | Pages estimées |
|---|---|---|---|
| **Page de garde & Remerciements** | Titre, noms, encadrant, date | Groupe | 2 |
| **Résumé / Abstract** | Résumé en français + anglais | Groupe | 1 |
| **Table des matières** | Générée automatiquement | Groupe | 1 |
| **1. Introduction générale** | Contexte e-commerce, motivations du projet | Abdoune Khadija | 3 |
| **2. Problématique & Objectifs** | Problèmes identifiés, objectifs du système | Abdoune Khadija | 3 |
| **3. État de l'art** | Outils existants, comparaison, pourquoi n8n | Laila ait ali | 4 |
| **4. Architecture globale** | Schéma architecture, choix techniques, stack | Laila ait ali | 4 |
| **5. Base de données** | Modélisation, ERD, tables Supabase, RLS | Iraoui Ibtissam | 6 |
| **6. Site client** | Pages développées, captures d'écran, flux utilisateur | Abdoune Khadija | 5 |
| **7. Dashboard admin** | Fonctionnalités, captures, Realtime, stats | Iraoui Ibtissam | 5 |
| **8. Workflows n8n** | Description des 6 workflows + schémas | Laila ait ali | 8 |
| **9. Intégration Ollama (IA locale)** | Modèle utilisé, prompts, résultats scoring | Laila ait ali | 4 |
| **10. Intégration WhatsApp** | Configuration API, cas d'usage, captures | Laila ait ali | 3 |
| **11. Tests & Validation** | 3 scénarios testés, résultats, captures n8n | Groupe | 4 |
| **12. Sécurité & Bonnes pratiques** | RLS, variables d'env, validation données | Iraoui Ibtissam | 3 |
| **13. Conclusion & Perspectives** | Bilan, difficultés rencontrées, améliorations futures | Abdoune Khadija | 3 |
| **Bibliographie & Webographie** | Sources, docs officielles | Groupe | 1 |
| **Annexes** | Exports JSON workflows, schéma SQL, prompts Ollama | Laila ait ali | — |

> **Règle d'assemblage** : Chaque membre envoie ses chapitres en `.docx` ou `.md` au plus tard en **semaine 7**. La mise en forme finale (police, pagination, en-têtes) est faite en groupe en semaine 8.

---

### 🎤 Division des slides de présentation

| Slides | Contenu | Présentateur |
|---|---|---|
| Slide 1 | Page de garde (titre, noms, date) | — |
| Slides 2–3 | Problématique & solution proposée | Abdoune Khadija |
| Slides 4–5 | Architecture globale & stack technologique | Laila ait ali |
| Slides 6–7 | Base de données & Dashboard admin (démo live) | Iraoui Ibtissam |
| Slides 8–9 | Site client (démo live) | Abdoune Khadija |
| Slides 10–11 | Workflows n8n (schémas + démo) | Laila ait ali |
| Slides 12–13 | Ollama & détection de fraude (démo scénario 2) | Laila ait ali |
| Slides 14–15 | WhatsApp & notifications (captures) | Laila ait ali |
| Slide 16 | Tests & résultats (3 scénarios) | Iraoui Ibtissam |
| Slide 17 | Conclusion & perspectives | Abdoune Khadija |

> **Durée estimée** : 20 min de présentation + 10 min de questions. Chaque membre présente ses propres slides.

---

## 👥 Équipe

| Étudiant | Rôle |  |
|---|---|---|
| **Abdoune Khadija** | Frontend & Expérience client |  |
| **Iraoui Ibtissam** | Base de données & Dashboard Admin |  |
| **Étudiant C** | Intégration WhatsApp, Ollama & Workflows n8n |  |

---

*Projet réalisé dans le cadre du PFA — Formation Ingénierie Informatique*
*Encadré par : Mohmmed Bousmah*
