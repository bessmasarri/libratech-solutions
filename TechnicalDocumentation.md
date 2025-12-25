# 🛠 Documentation Technique - LibraTech

## 🏗 Architecture du Système
LibraTech est une application web moderne basée sur la stack **LAPP** (Lucide, App Router, Postgres, Prisma/Supabase) adaptée pour Next.js 14+.

- **Frontend** : Next.js 14+ (App Router), React 19, Tailwind CSS.
- **Backend-as-a-Service** : Supabase (Auth, PostgreSQL, Real-time).
- **Composants UI** : Composants sur mesure optimisés pour la lecture et l'administration.

---

## 💾 Schéma de la Base de Données

### Tables Principales
1.  **`profiles`** : Stocke les informations utilisateurs et les rôles (`reader`, `admin`, `supervisor`).
2.  **`books`** : Inventaire des volumes avec gestion du stock (`quantity`, `available_quantity`) et métadonnées (**ISBN**, catégorie).
3.  **`loans`** : Registre des emprunts avec dates d'échéance et statuts (`active`, `returned`, `overdue`).
4.  **`reservations`** : File d'attente pour les livres non disponibles.

---

## ⚙️ Fonctions Stockées (RPC)

Pour garantir l'intégrité des données, les opérations critiques sont gérées par des procédures PostgreSQL :

### `borrow_book(p_book_id uuid)`
- Vérifie la disponibilité (`available_quantity > 0`).
- Décrémente le stock.
- Crée une entrée dans la table `loans`.
- Met à jour le statut du livre.

### `reserve_book(p_book_id uuid)`
- Enregistre une intention de lecture dans la table `reservations`.

---

## 🔐 Sécurité et RLS (Row Level Security)
Le projet utilise les politiques RLS de Supabase pour restreindre l'accès :
- **Lecteurs** : Peuvent voir tous les livres, mais ne peuvent modifier que leur propre profil et voir leurs propres emprunts.
- **Responsables** : Ont les droits `ALL` sur les tables `books`, `loans` et `profiles`.

---

## 📈 Visualisation de Données
Le tableau de bord utilise des calculs côté client pour générer des graphiques SVG/CSS dynamiques, évitant ainsi les dépendances lourdes et garantissant des performances optimales même sur des configurations modestes.

---
*LibraTech Solutions - Expertise en Archivage Numérique.*
