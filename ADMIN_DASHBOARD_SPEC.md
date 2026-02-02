# Spécifications du Dashboard Super Admin

## Vue d'ensemble
Le dashboard super admin permet de gérer tous les aspects de l'application Crypto Tracker.

---

## 1. Authentification et Sécurité

### 1.1 Service d'authentification admin
- **AdminService** : Service dédié pour la gestion des admins
- Vérification des permissions et rôles
- Sessions sécurisées avec expiration
- Logs de connexion/déconnexion

### 1.2 Écran de connexion
- **AdminLoginScreen** : Interface de connexion sécurisée
- Authentification à deux facteurs (2FA) optionnelle
- Récupération de mot de passe
- Protection contre les tentatives de connexion

---

## 2. Dashboard Principal

### 2.1 Vue d'ensemble
- **AdminDashboardScreen** : Tableau de bord principal
- Statistiques en temps réel :
  - Nombre total d'utilisateurs
  - Utilisateurs actifs (24h, 7j, 30j)
  - Cours complétés
  - Tests réussis
  - Revenus/statistiques financières (si applicable)
- Graphiques de tendances
- Alertes et notifications importantes

---

## 3. Gestion des Utilisateurs

### 3.1 Liste des utilisateurs
- Affichage de tous les utilisateurs
- Recherche par nom, email, téléphone
- Filtres :
  - Par niveau
  - Par statut (actif/inactif)
  - Par date d'inscription
  - Par progression
- Tri par colonnes
- Pagination

### 3.2 Détails utilisateur
- Profil complet
- Historique d'activité
- Progression dans les cours
- Résultats des tests
- Transactions/investissements simulés
- Statistiques personnelles

### 3.3 Actions sur les utilisateurs
- Modifier les informations
- Réinitialiser le mot de passe
- Activer/Désactiver le compte
- Supprimer le compte
- Débloquer manuellement des niveaux
- Attribuer de l'XP manuellement
- Envoyer des notifications personnalisées

---

## 4. Gestion des Cours

### 4.1 Liste des cours
- Vue de tous les cours par niveau
- Statut (actif/inactif)
- Nombre de vues
- Taux de réussite

### 4.2 Création/Modification de cours
- Éditeur de cours :
  - Titre et description
  - Contenu (texte, images, vidéos)
  - Points clés
  - Icône
  - Niveau associé
- Prévisualisation
- Sauvegarde automatique

### 4.3 Actions sur les cours
- Activer/Désactiver
- Modifier
- Supprimer
- Dupliquer
- Réorganiser l'ordre

---

## 5. Gestion des Questions de Test

### 5.1 Gestion par cours
- Liste des questions par cours
- Création de nouvelles questions :
  - Question
  - 4 réponses possibles
  - Réponse correcte
  - Explication (optionnelle)
- Modification
- Suppression
- Réorganisation

### 5.2 Statistiques des questions
- Taux de réussite par question
- Questions les plus difficiles
- Questions les plus faciles

---

## 6. Gestion des Niveaux et Progression

### 6.1 Configuration des niveaux
- Modifier les seuils XP par niveau
- Modifier les noms des niveaux
- Ajouter/Supprimer des niveaux
- Définir les prérequis

### 6.2 Gestion de la progression
- Débloquer manuellement des niveaux pour un utilisateur
- Réinitialiser la progression d'un utilisateur
- Ajuster l'XP d'un utilisateur
- Voir la progression globale

---

## 7. Statistiques et Analytics

### 7.1 Statistiques utilisateurs
- Nombre total d'utilisateurs
- Nouveaux utilisateurs (par période)
- Utilisateurs actifs
- Répartition par niveau
- Taux de rétention
- Taux de complétion des cours

### 7.2 Statistiques des cours
- Nombre de vues par cours
- Taux de complétion par cours
- Taux de réussite aux tests
- Cours les plus populaires
- Cours les moins populaires
- Temps moyen de lecture

### 7.3 Statistiques des tests
- Taux de réussite global
- Taux de réussite par cours
- Taux de réussite par niveau
- Questions les plus difficiles
- Temps moyen par test

---

## 8. Gestion des Activités

### 8.1 Logs d'activité
- Historique complet des actions utilisateurs
- Filtres par :
  - Type d'action
  - Utilisateur
  - Date
  - Niveau
- Export des logs

### 8.2 Audit trail
- Logs des actions admin
- Qui a fait quoi et quand
- Modifications de données sensibles

---

## 9. Gestion des Catégories de Cryptos

### 9.1 CRUD des catégories
- Créer une catégorie
- Modifier une catégorie
- Supprimer une catégorie
- Upload d'icônes personnalisées
- Définir les cryptos par catégorie

---

## 10. Gestion des Prédictions AI

### 10.1 Modération des prédictions
- Voir toutes les prédictions générées
- Valider/Rejeter des prédictions
- Modifier les prédictions
- Supprimer les prédictions
- Voir les statistiques de précision

### 10.2 Configuration de l'AI
- Ajuster les paramètres de l'algorithme
- Modifier les seuils de confiance
- Activer/Désactiver certaines fonctionnalités

---

## 11. Gestion des Alertes de Sécurité

### 11.1 Configuration des alertes
- Définir les seuils d'alerte
- Configurer les types d'alertes
- Activer/Désactiver les notifications

### 11.2 Modération des alertes
- Voir toutes les alertes générées
- Valider/Rejeter des alertes
- Modifier les alertes
- Historique des alertes

---

## 12. Notifications Push

### 12.1 Envoi de notifications
- Notifications personnalisées
- Notifications de groupe
- Notifications globales
- Annonces importantes
- Programmation de notifications

### 12.2 Gestion des notifications
- Historique des notifications envoyées
- Statistiques d'ouverture
- Templates de notifications

---

## 13. Gestion des Contenus Éducatifs

### 13.1 Glossaire
- Ajouter/Modifier/Supprimer des termes
- Catégorisation
- Recherche

### 13.2 Articles éducatifs
- Créer/Modifier/Supprimer des articles
- Gestion des catégories
- Publication/Dépublier

### 13.3 Quiz
- Créer/Modifier/Supprimer des quiz
- Gestion des questions
- Statistiques de participation

---

## 14. Rapports

### 14.1 Rapports personnalisés
- Créer des rapports sur mesure
- Sélectionner les métriques
- Période personnalisée
- Graphiques et visualisations

### 14.2 Export de données
- Export CSV
- Export PDF
- Export Excel
- Programmation d'exports automatiques

---

## 15. Paramètres de l'Application

### 15.1 Maintenance
- Mode maintenance
- Message de maintenance
- Programmation de la maintenance

### 15.2 Versions
- Gestion des versions de l'app
- Notes de version
- Forcer la mise à jour

### 15.3 Fonctionnalités
- Activer/Désactiver des fonctionnalités
- Fonctionnalités en bêta
- A/B testing

---

## 16. Gestion des Rôles et Permissions

### 16.1 Création de rôles
- Créer des rôles personnalisés
- Définir les permissions par rôle
- Sous-admins avec permissions limitées

### 16.2 Attribution de rôles
- Assigner des rôles aux utilisateurs
- Modifier les permissions
- Voir les utilisateurs par rôle

---

## 17. Gestion des Transactions

### 17.1 Suivi des investissements simulés
- Voir toutes les transactions
- Statistiques par utilisateur
- Statistiques globales
- Export des données

---

## 18. Modération

### 18.1 Modération des contenus
- Modérer les commentaires (si applicable)
- Modérer les avis
- Signaler du contenu inapproprié

---

## 19. Sauvegarde et Restauration

### 19.1 Sauvegarde
- Sauvegardes automatiques
- Sauvegardes manuelles
- Configuration de la fréquence

### 19.2 Restauration
- Restaurer depuis une sauvegarde
- Restaurer des données spécifiques
- Historique des sauvegardes

---

## 20. Gestion des Mises à Jour

### 20.1 Changelog
- Ajouter des notes de version
- Historique des changements
- Communication aux utilisateurs

### 20.2 Annonces
- Créer des annonces
- Programmer des annonces
- Cibler des groupes d'utilisateurs

---

## 21. Interface et Design

### 21.1 Design responsive
- Interface adaptée mobile/tablette/desktop
- Navigation intuitive
- Thème sombre/clair

### 21.2 UX/UI
- Tableaux interactifs
- Graphiques visuels
- Filtres avancés
- Recherche rapide
- Actions en lot

---

## Structure des Fichiers à Créer

```
lib/
├── screens/
│   └── admin/
│       ├── admin_login_screen.dart
│       ├── admin_dashboard_screen.dart
│       ├── admin_users_screen.dart
│       ├── admin_user_detail_screen.dart
│       ├── admin_courses_screen.dart
│       ├── admin_course_editor_screen.dart
│       ├── admin_questions_screen.dart
│       ├── admin_levels_screen.dart
│       ├── admin_stats_screen.dart
│       ├── admin_activities_screen.dart
│       ├── admin_categories_screen.dart
│       ├── admin_predictions_screen.dart
│       ├── admin_alerts_screen.dart
│       ├── admin_notifications_screen.dart
│       ├── admin_content_screen.dart
│       ├── admin_reports_screen.dart
│       ├── admin_settings_screen.dart
│       ├── admin_roles_screen.dart
│       └── admin_backup_screen.dart
├── services/
│   ├── admin_service.dart
│   ├── admin_stats_service.dart
│   └── admin_audit_service.dart
├── models/
│   ├── admin_user.dart
│   ├── admin_stats.dart
│   └── admin_activity.dart
└── widgets/
    └── admin/
        ├── admin_stat_card.dart
        ├── admin_user_card.dart
        ├── admin_chart_widget.dart
        └── admin_data_table.dart
```

---

## Priorités d'Implémentation

### Phase 1 (Essentiel)
1. Authentification admin
2. Dashboard principal avec statistiques de base
3. Gestion des utilisateurs (liste, détails, actions de base)
4. Gestion des cours (CRUD de base)

### Phase 2 (Important)
5. Gestion des questions de test
6. Statistiques détaillées
7. Gestion des niveaux et progression
8. Logs d'activité

### Phase 3 (Amélioration)
9. Notifications push
10. Rapports et exports
11. Gestion des rôles
12. Modération des contenus

### Phase 4 (Avancé)
13. Sauvegarde/restauration
14. Gestion des mises à jour
15. A/B testing
16. Analytics avancés
