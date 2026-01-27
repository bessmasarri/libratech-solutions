# 📚 LibraTech Solutions - Intelligent Library Management

**LibraTech** est une solution complète de gestion de bibliothèque, conçue pour offrir une expérience fluide tant pour les **Lecteurs** que pour les **Responsables** de bibliothèque.

![LibraTech Dashboard](/public/next.svg) <!-- Placeholder for a real logo/banner if needed -->

## ✨ Fonctionnalités Clés

### 📖 Pour les Lecteurs (Adhérents)
- **Catalogue Inteligent** : Recherche par titre, auteur et **ISBN**.
- **Filtres Avancés** : Affichage des livres "En rayon uniquement".
- **Notifications Réelles** : Alertes pour les retards de prêt et la disponibilité des livres réservés.
- **Ma Carte** : Suivi en temps réel des emprunts et réservations en cours.

### 🛠 Pour les Responsables (Admin)
- **Registre Complet** : Interface d'ajout et d'édition rapide (Inline editing) des volumes.
- **Gestion ISBN** : Support natif des codes ISBN pour un inventaire professionnel.
- **Analytique Hub** : Tableaux de bord interactifs montrant la distribution des catégories et l'état des prêts.
- **Gestion des Flux** : Suivi simplifié des retours et des membres.

---

## 🚀 Installation et Démarrage

### Prérequis
- Node.js 18+
- Un compte [Supabase](https://supabase.com)

### Étapes
1. **Cloner le projet**
   ```bash
   git clone https://github.com/votre-repo/libra.git
   cd libra
   ```
2. **Installer les dépendances**
   ```bash
   npm install
   ```
3. **Configurer les variables d'environnement**
   Créez un fichier `.env.local` :
   ```env
   NEXT_PUBLIC_SUPABASE_URL=votre_url_supabase
   NEXT_PUBLIC_SUPABASE_ANON_KEY=votre_cle_anon_supabase
   ```
4. **Lancer le serveur**
   ```bash
   npm run dev
   ```

---

## 🏗 Architecture Technique
- **Framework** : Next.js 14+ (App Router)
- **Base de Données** : PostgreSQL via Supabase
- **Authentification** : Supabase Auth (RBAC)
- **Styling** : Tailwind CSS
- **Standard** : Conforme aux exigences **ISO/IEC 29110 (Basic Profile)**.



---
*Développé par bessma sarri pour LibraTech Solutions.*

https://drive.google.com/drive/u/0/folders/1LtshJivBYjrX4V-0NZcXpEl0xPm02wxY?fbclid=IwY2xjawNR7p5leHRuA2FlbQIxMQABHoLq5B-rJGhqmIL4YVUE2i6vS3J7lY63gfTsWlj2S5Pxs8iOyOuRDF9dHGBR_aem_VFLUwd12cw3BsQAeDw4-Bw

-------------------------------------------------------------------------------
🌐 ACCÈS AUX RÉALISATIONS
-------------------------------------------------------------------------------

🔗 **Site déployé (Lecteur)**  
https://libratech-solutions.netlify.app/

🔗 **Site déployé (Responsable / Admin)**  
https://libratech-solutions.netlify.app/admin-login

🔗 **Code source (GitHub)**  
https://github.com/bessmasarri/libratech-solutions

🔗 **Dossier ISO – 10 Étapes + code (LTS_biblio.zip)**  
https://drive.google.com/drive/folders/1LtshJivBYjrX4V-0NZcXpEl0xPm02wxY?usp=drive_link

-------------------------------------------------------------------------------
🔑 COMPTES DE TEST
-------------------------------------------------------------------------------

### 1️⃣ Rôle Responsable (Bibliothécaire)
- **Email** : mahfouf.asma@gmail.com  
- **Mot de passe** : 123456  

### 2️⃣ Rôle Lecteur (Utilisateur)
- **Email** : userm@gmail.com  
- **Mot de passe** : 123456  

📝 *La création de nouveaux comptes lecteurs est également disponible depuis l’interface utilisateur.*

