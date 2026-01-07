# 💄 GLOW - Application Mobile de Réservation de Services de Beauté

## 📱 Vue d'ensemble

**GLOW** est une application mobile Flutter complète et moderne qui permet aux clients de réserver des services de beauté auprès de prestataires professionnels. L'application propose une expérience utilisateur fluide avec des fonctionnalités avancées telles que la géolocalisation, les notifications en temps réel, les avis et les évaluations, et une gestion complète des réservations.

**Version:** 6.0  
**Statut:** En développement  
**Plateforme:** Flutter (iOS, Android, Web, Windows, macOS, Linux)

---

## ✨ Fonctionnalités Principales

### 👥 Pour les Clients
- ✅ Inscription et connexion sécurisée
- ✅ Parcourir les prestataires et services
- ✅ Recherche et filtrage par catégorie
- ✅ Voir les prestataires sur une carte (géolocalisation)
- ✅ Créer et gérer les réservations
- ✅ Noter et évaluer les services
- ✅ Ajouter des prestataires favoris
- ✅ Historique complet des réservations
- ✅ Notifications en temps réel
- ✅ Gestion du profil et préférences

### 👨‍💼 Pour les Prestataires
- ✅ Inscription et vérification
- ✅ Créer et gérer les services
- ✅ Définir les heures d'ouverture
- ✅ Gestion des réservations (accepter/refuser)
- ✅ Agenda interactif
- ✅ Notifications des nouvelles réservations
- ✅ Historique des réservations
- ✅ Tableau de bord avec statistiques
- ✅ Gestion du profil et de la boutique

### 🔔 Notifications
- Nouvelles demandes de réservation
- Confirmation/refus de réservations
- Rappels avant les rendez-vous (1 heure)
- Notifications push en temps réel

---

## 🏗️ Architecture du Projet

```
mobile-v6/
├── lib/
│   ├── main.dart                 # Point d'entrée principal
│   ├── firebase_options.dart     # Configuration Firebase
│   │
│   ├── models/                   # Modèles de données (5 modèles)
│   │   ├── service_model.dart    # Modèle pour les services
│   │   ├── booking_model.dart    # Modèle pour les réservations
│   │   ├── provider_model.dart   # Modèle pour les prestataires
│   │   ├── client_model.dart     # Modèle pour les clients
│   │   └── notification_model.dart # Modèle pour les notifications
│   │
│   ├── controllers/              # Logique métier
│   │   ├── auth_controller.dart           # Authentification
│   │   ├── booking_controller.dart        # Gestion des réservations
│   │   ├── service_controller.dart        # Gestion des services
│   │   ├── provider_controller.dart       # Gestion des prestataires
│   │   └── notification_controller.dart   # Gestion des notifications
│   │
│   ├── pages/                    # Écrans (UI)
│   │   ├── splash_page.dart                  # Écran de démarrage
│   │   ├── welcome_page.dart                 # Bienvenue
│   │   ├── user_type_page.dart               # Choix du type d'utilisateur
│   │   ├── sign_in_page.dart                 # Connexion
│   │   ├── sign_up_page.dart                 # Inscription
│   │   │
│   │   ├── CLIENT PAGES:
│   │   ├── client_main_page.dart             # Navigation principale client
│   │   ├── client_dashboard.dart             # Tableau de bord client
│   │   ├── browse_services_page.dart         # Parcourir services
│   │   ├── category_providers_page.dart      # Fournisseurs par catégorie
│   │   ├── provider_details_page.dart        # Détails du prestataire
│   │   ├── providers_map_page.dart           # Carte des prestataires
│   │   ├── create_booking_page.dart          # Créer une réservation
│   │   ├── my_bookings_page.dart             # Mes réservations
│   │   ├── booking_history_page.dart         # Historique des réservations
│   │   ├── account_page.dart                 # Compte client
│   │   ├── notifications_page.dart           # Notifications
│   │   ├── agenda_page.dart                  # Agenda client
│   │   │
│   │   ├── PROVIDER PAGES:
│   │   ├── provider_main_page.dart           # Navigation principale prestataire
│   │   ├── provider_dashboard.dart           # Tableau de bord prestataire
│   │   ├── provider_services_page.dart       # Gestion des services
│   │   ├── add_service_page.dart             # Ajouter un service
│   │   ├── provider_profile_page.dart        # Profil du prestataire
│   │   ├── provider_agenda_page.dart         # Agenda du prestataire
│   │   ├── provider_account_page.dart        # Compte du prestataire
│   │   ├── provider_notifications_page.dart  # Notifications prestataire
│   │   └── bootstrap_page.dart               # Page de démarrage
│   │
│   ├── widgets/                  # Composants réutilisables
│   │   └── client_name_widget.dart   # Widget affichant le nom du client
│   │
│   ├── utils/                    # Utilitaires
│   │
│   └── assets/                   # Ressources (images, etc.)
│
├── android/                      # Configuration Android
├── ios/                          # Configuration iOS
├── web/                          # Configuration Web
├── windows/                      # Configuration Windows
├── macos/                        # Configuration macOS
├── linux/                        # Configuration Linux
│
├── pubspec.yaml                  # Dépendances Flutter
├── firebase.json                 # Configuration Firebase
├── analysis_options.yaml         # Options d'analyse
└── README.md                     # Documentation
```

---

## 📊 Modèles de Données

### 1. **ServiceModel**
Représente un service proposé par un prestataire.

```dart
- id: String (identifiant unique)
- providerId: String (ID du prestataire)
- providerName: String (nom du prestataire)
- serviceName: String (nom du service)
- description: String (description détaillée)
- price: double (prix du service)
- duration: int (durée en minutes)
- category: String (catégorie du service)
- imageUrl: String (image du service)
- isAvailable: bool (disponibilité)
- createdAt: DateTime (date de création)
```

### 2. **BookingModel**
Représente une réservation effectuée par un client.

```dart
- id: String (identifiant unique)
- clientId: String (ID du client)
- clientName: String (nom du client)
- providerId: String (ID du prestataire)
- providerName: String (nom du prestataire)
- serviceId: String (ID du service)
- serviceName: String (nom du service)
- price: double (prix)
- duration: int (durée en minutes)
- bookingDate: DateTime (date de la réservation)
- status: String (pending, confirmed, in-progress, completed, cancelled)
- createdAt: DateTime (date de création)
- rating: double? (note donnée)
- isRated: bool (si elle a été notée)
```

### 3. **ProviderModel**
Représente un prestataire de services.

```dart
- id: String (identifiant unique)
- fullName: String (nom complet)
- email: String (email)
- phoneNumber: String? (numéro de téléphone)
- latitude: double? (latitude pour géolocalisation)
- longitude: double? (longitude pour géolocalisation)
- address: String? (adresse)
- specialty: String? (spécialité)
- shopName: String? (nom de la boutique)
- isAvailable: bool (disponibilité)
- createdAt: DateTime? (date de création)
- startingHour: int? (heure d'ouverture)
- closingHour: int? (heure de fermeture)
```

### 4. **ClientModel**
Représente un client utilisateur.

```dart
- id: String (identifiant unique)
- fullName: String (nom complet)
- email: String (email)
- phoneNumber: String? (numéro de téléphone)
- profilePictureUrl: String? (URL de la photo de profil)
- latitude: double? (latitude)
- longitude: double? (longitude)
- address: String? (adresse)
- createdAt: DateTime? (date de création)
- pushNotifications: bool (notifications activées)
- favoriteProviders: List<String> (prestataires favoris)
```

### 5. **NotificationModel**
Représente une notification.

```dart
- id: String (identifiant unique)
- userId: String (ID de l'utilisateur)
- title: String (titre)
- message: String (contenu du message)
- type: String (new_booking, booking_accepted, booking_declined, etc.)
- isRead: bool (si lue)
- createdAt: DateTime (date de création)
- bookingId: String? (ID de réservation associée)
```

---

## 🔧 Contrôleurs (Business Logic)

### 1. **AuthController**
Gère l'authentification et la création de comptes.

**Méthodes principales:**
- `signUp()` - Créer un compte (client ou prestataire)
- `signIn()` - Se connecter
- `signOut()` - Se déconnecter
- `getCurrentUser()` - Obtenir l'utilisateur actuellement connecté

### 2. **BookingController**
Gère la création et la modification des réservations.

**Méthodes principales:**
- `createBooking()` - Créer une nouvelle réservation
- `getClientBookings()` - Obtenir les réservations d'un client
- `getProviderBookings()` - Obtenir les réservations d'un prestataire
- `updateBookingStatus()` - Mettre à jour le statut
- `rateBooking()` - Noter une réservation

### 3. **ServiceController**
Gère les services.

**Méthodes principales:**
- `createService()` - Créer un service
- `getAllServices()` - Obtenir tous les services
- `getServicesByCategory()` - Obtenir services par catégorie
- `getProviderServices()` - Obtenir services d'un prestataire
- `updateService()` - Modifier un service
- `deleteService()` - Supprimer un service

### 4. **ProviderController**
Gère les prestataires.

**Méthodes principales:**
- `getProviderById()` - Obtenir les détails d'un prestataire
- `getProvidersByCategory()` - Obtenir prestataires par catégorie
- `searchProviders()` - Rechercher des prestataires
- `updateProviderAvailability()` - Modifier la disponibilité
- `updateProviderProfile()` - Mettre à jour le profil

### 5. **NotificationController**
Gère les notifications.

**Méthodes principales:**
- `createNotification()` - Créer une notification
- `getUserNotifications()` - Obtenir notifications d'un utilisateur
- `markAsRead()` - Marquer comme lue
- `markAllAsRead()` - Marquer tout comme lu
- `notifyNewBooking()` - Notifier nouvelle réservation
- `notifyBookingAccepted()` - Notifier confirmation
- `notifyBookingDeclined()` - Notifier refus
- `checkUpcomingBookings()` - Vérifier les réservations imminentes

---

## 🎨 Pages & Écrans Principaux

### Client
| Page | Description |
|------|-------------|
| `SplashPage` | Écran de démarrage avec animation |
| `WelcomePage` | Page d'accueil |
| `UserTypePage` | Sélection du type d'utilisateur |
| `SignInPage` | Connexion |
| `SignUpPage` | Inscription |
| `ClientDashboard` | Tableau de bord principal |
| `BrowseServicesPage` | Parcourir et chercher des services |
| `CategoryProvidersPage` | Voir prestataires par catégorie |
| `ProviderDetailsPage` | Détails complets du prestataire |
| `ProvidersMapPage` | Afficher prestataires sur carte |
| `CreateBookingPage` | Créer une nouvelle réservation |
| `MyBookingsPage` | Réservations actuelles |
| `BookingHistoryPage` | Historique complet |
| `AgendaPage` | Agenda des rendez-vous |
| `NotificationsPage` | Centre de notifications |
| `AccountPage` | Gestion du profil |

### Prestataire
| Page | Description |
|------|-------------|
| `ProviderDashboard` | Tableau de bord du prestataire |
| `ProviderServicesPage` | Gestion des services |
| `AddServicePage` | Ajouter un nouveau service |
| `ProviderProfilePage` | Profil publique |
| `ProviderAgendaPage` | Agenda et disponibilités |
| `ProviderAccountPage` | Gestion du compte |
| `ProviderNotificationsPage` | Notifications reçues |

---

## 🔐 Configuration Firebase

### Collections Firestore

```
firestore/
├── clients/              (Données des clients)
├── providers/            (Données des prestataires)
├── services/             (Services disponibles)
├── bookings/             (Réservations)
└── notifications/        (Notifications)
```

### Authentification
- Authentification Firebase (Email/Password)
- Récupération de mot de passe
- Vérification d'email

---

## 🚀 Installation & Configuration

### Prérequis
- Flutter SDK (version 3.0 ou supérieure)
- Dart SDK
- Firebase CLI
- Xcode (pour iOS)
- Android Studio (pour Android)

### Étapes d'installation

1. **Cloner le projet**
```bash
git clone <repository-url>
cd mobile-v6
```

2. **Installer les dépendances**
```bash
flutter pub get
```

3. **Configuration Firebase**
```bash
# Configurer Firebase pour votre projet
flutterfire configure
```

4. **Générer les fichiers de code**
```bash
# Générer les fichiers Dart pour Freezed, etc.
flutter pub run build_runner build
```

5. **Lancer l'application**
```bash
# En développement
flutter run

# Sur un appareil spécifique
flutter run -d <device-id>

# Build de production
flutter build apk      # Android APK
flutter build ios      # iOS
flutter build web      # Web
```

---

## 📦 Dépendances Principales

```yaml
# UI & Navigation
flutter: sdk
material_you: ^1.0.0
google_fonts: ^6.0.0

# Firebase
firebase_core: ^2.0.0
cloud_firestore: ^4.0.0
firebase_auth: ^4.0.0

# Géolocalisation & Cartes
geolocator: ^9.0.0
google_maps_flutter: ^2.0.0

# État & Gestion des données
provider: ^6.0.0

# Utilitaires
intl: ^0.19.0
uuid: ^4.0.0

# Notifications
flutter_local_notifications: ^14.0.0
firebase_messaging: ^14.0.0
```

---

## 💾 Flux de Données

### Authentification
```
SignIn/SignUp Page → AuthController → Firebase Auth → Firestore
                                                    ↓
                              Redirection Client/Provider Dashboard
```

### Réservation
```
CreateBooking Page → BookingController → Firestore + Notifications
                                      ↓
                        NotificationController → Provider
                                      ↓
                        Provider Dashboard (notification)
```

### Notifications
```
Events (Booking, Status change) → NotificationController → Firestore
                                                        ↓
                                    Client/Provider App (StreamBuilder)
```

---

## 🎯 Cas d'Utilisation Principaux

### Scénario Client
1. Inscription/Connexion
2. Parcourir les services disponibles
3. Sélectionner un prestataire
4. Créer une réservation
5. Recevoir une notification de confirmation
6. Noter le service après utilisation
7. Voir historique des réservations

### Scénario Prestataire
1. Inscription/Vérification
2. Créer ses services
3. Définir ses heures d'ouverture
4. Recevoir des demandes de réservation
5. Accepter/Refuser les demandes
6. Gérer son agenda
7. Voir ses revenus et statistiques

---

## 🧪 Tests

### Tests unitaires
```bash
flutter test
```

### Tests d'intégration
```bash
flutter drive --target=test_driver/app.dart
```

---

## 📈 Analyse de Performance

- **Lazy Loading**: Images et données chargées à la demande
- **Caching**: Mise en cache locale des données
- **Pagination**: Limiter les requêtes Firestore
- **Optimisation**: Requêtes Firestore optimisées avec index

---

## 🔒 Sécurité

- ✅ Authentification Firebase sécurisée
- ✅ Règles Firestore (Security Rules) configurées
- ✅ HTTPS pour toutes les communications
- ✅ Hash des mots de passe (Firebase)
- ✅ Validation des données côté client et serveur
- ✅ Gestion sécurisée des tokens

---

## 🌐 Localisation

L'application supporte plusieurs langues:
- Français 🇫🇷
- Anglais 🇺🇸
- (Extensible à d'autres langues)

---

## 🐛 Débogage

### Logs
- Utilisez `debugPrint()` pour les logs
- Console de Firebase pour les erreurs serveur
- DevTools de Flutter pour l'inspection de l'état

### Problèmes Courants

| Problème | Solution |
|----------|----------|
| Firebase non initialisé | Vérifier `firebase_options.dart` |
| Permissions manquantes | Configurer dans `AndroidManifest.xml` et `Info.plist` |
| Notifications ne fonctionnent pas | Vérifier Firebase Cloud Messaging |
| Erreurs Firestore | Vérifier les Security Rules |

---

## 📚 Documentation Supplémentaire

- [Firebase Documentation](https://firebase.flutter.dev/)
- [Flutter Documentation](https://flutter.dev/docs)
- [Google Maps Flutter](https://pub.dev/packages/google_maps_flutter)
- [Cloud Firestore](https://firebase.google.com/docs/firestore)

---

## 👥 Contribution

Les contributions sont bienvenues! Pour contribuer:

1. Fork le repository
2. Créer une branche (`git checkout -b feature/AmazingFeature`)
3. Commit les changements (`git commit -m 'Add AmazingFeature'`)
4. Push vers la branche (`git push origin feature/AmazingFeature`)
5. Ouvrir une Pull Request

### Lignes Directrices
- Respecter les conventions de code Dart
- Ajouter des tests pour nouvelles fonctionnalités
- Documenter les changements majeurs
- Mettre à jour ce README si nécessaire



