# 📄 ISO/IEC 29110-4-1 : Document de Conception (Basic Profile)

## 1. Conception de l'Architecture
LibraTech suit une architecture de type **Client-Server** découplée :
- **Client (Frontend)** : Next.js orchestre le rendu et la navigation.
- **Service (BaaS)** : Supabase gère la persistance, l'identité et les triggers de base de données.

## 2. Conception de la Base de Données
Le schéma est normalisé en **3NF** pour éviter les redondances :
- `profiles` <-> `loans` : 1-N (Un lecteur a plusieurs emprunts).
- `books` <-> `loans` : 1-N (Un livre peut être emprunté plusieurs fois historiquement).
- `books` <-> `reservations` : 1-N.

## 3. Conception de l'Interface (UI/UX)
- **Palette de couleurs** : Basée sur le "Golden Library" (Or #D4AF37 et Ardoise).
- **Typographie** : Combinaison de *Inter* (Sans-serif) pour la lisibilité et *Lora* (Serif) pour l'aspect littéraire premium.
- **Responsive** : Utilisation de grilles CSS adaptatives pour garantir le fonctionnement sur portables (tablettes des bibliothécaires).

---
*Généré pour la conformité ISO/IEC 29110.*
