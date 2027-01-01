# Fiche Play Store : DIF Pass

Les intitulés de la Play Console peuvent varier légèrement. Le **Tableau de bord**
de l'application liste les tâches restantes et mène à chaque formulaire.

## 1. Textes

**Où :** Développer > Présence sur le Play Store > Fiche Play Store principale.
Langue par défaut : français. Ajoutez l'anglais avec « Gérer les traductions ».

### Nom de l'application (30 caractères max), les deux langues

```
DIF Pass
```

### Description courte, français (80 max)

```
Créez vos tickets QR et contrôlez les entrées, même sans internet.
```

### Description courte, anglais

```
Create QR code tickets and check people in, even without internet.
```

### Description complète, français (4000 max)

```
DIF Pass vous aide à organiser les entrées et les distributions : un ticket, un passage. Tout fonctionne sur votre téléphone, sans connexion internet.

POUR QUI ?
Écoles, associations, concerts, réunions, réceptions, remises de dons, cantines, ou toute personne qui doit savoir qui est déjà passé.

COMMENT ÇA MARCHE
1. Créez votre événement : nom, date, lieu et logo.
2. Ajoutez les bénéficiaires, un par un ou par fichier CSV.
3. Générez les tickets à QR code, puis imprimez-les ou partagez-les.
4. Scannez à l'entrée : le résultat s'affiche aussitôt.

AU CONTRÔLE
• Vert : passage enregistré
• Orange : déjà enregistré, avec l'heure
• Rouge : ticket inconnu
• Ticket perdu ? Retrouvez la personne par son nom
• Lampe torche pour les soirées
• Compteur des personnes passées

ADAPTÉ À VOTRE ÉVÉNEMENT
• Mode simple (un seul passage) ou entrées et sorties multiples
• Champs personnalisés et photo du bénéficiaire
• Tickets sans nom, jusqu'à 500 à la fois
• Trois modèles de tickets
• Historique des passages

VOS DONNÉES
• Aucun compte à créer, aucune publicité
• Vos événements, bénéficiaires et photos restent sur votre téléphone
• Sauvegarde exportable et restaurable quand vous le voulez
• Le partage de statistiques d'usage est désactivé par défaut

BON À SAVOIR
Pour l'instant, le contrôle se fait sur un seul téléphone. La synchronisation entre plusieurs appareils est prévue.

Disponible en français et en anglais.
```

### Description complète, anglais

```
DIF Pass helps you run entrances and distributions: one ticket, one entry. Everything works on your phone, without an internet connection.

WHO IS IT FOR?
Schools, associations, concerts, meetings, receptions, donation handouts, canteens, or anyone who needs to know who has already come through.

HOW IT WORKS
1. Create your event: name, date, place and logo.
2. Add beneficiaries one by one or from a CSV file.
3. Generate QR code tickets, then print or share them.
4. Scan at the door: the result shows at once.

AT THE DOOR
• Green: entry recorded
• Orange: already recorded, with the time
• Red: unknown ticket
• Lost ticket? Find the person by name
• Flashlight for evening events
• Live count of people checked in

FITS YOUR EVENT
• Single entry, or several entries and exits
• Custom fields and beneficiary photo
• Unnamed tickets, up to 500 at a time
• Three ticket designs
• Entry history

YOUR DATA
• No account, no ads
• Your events, beneficiaries and photos stay on your phone
• Export and restore a backup whenever you like
• Usage statistics sharing is off by default

GOOD TO KNOW
For now, check-in runs on a single phone. Syncing several devices is planned.

Available in French and English.
```

## 2. Images

**Où :** même page, section « Éléments graphiques ».

| Élément | Format | Fichier |
|---|---|---|
| Icône | 512×512 | `assets/brand/vector/icon_play_512.png` |
| Bannière (image de présentation) | 1024×500 | `distribution/store/feature-graphic-fr.png` et `-en.png` |
| Captures téléphone | 2 minimum, 4 à 8 conseillées | à faire, voir ci-dessous |

**Captures :** Play refuse une image dont le grand côté dépasse le double du petit.
Les captures du Tecno (720×1612) sont trop hautes et doivent être recadrées.
Prenez-les avec des données fictives : liste des événements, écran d'un
événement, scan réussi (vert), « déjà enregistré » (orange), ticket, tickets.
Les captures pour tablettes sont facultatives pour commencer.

## 3. Catégorie et contact

**Où :** Développer > Présence sur le Play Store > Paramètres de la fiche.

- Type : Application. Catégorie : **Événements**
- E-mail (public) : `contact.difpass@difcorporation.com` (il doit recevoir le courrier)
- Site Web : `https://dif-pass.web.app/`

## 4. Déclarations « Contenu de l'application »

**Où :** Surveiller et améliorer > Règlement et programmes > Contenu de l'application.

| Formulaire | Réponse |
|---|---|
| Politique de confidentialité | `https://dif-pass.web.app/privacy/` |
| Accès à l'application | Toutes les fonctionnalités sont accessibles sans restriction |
| Annonces | Non, pas d'annonces |
| Classification du contenu | Catégorie utilitaire / productivité ; « Non » à la violence, au sexe, au langage grossier, aux drogues, aux jeux d'argent, aux achats et aux échanges entre utilisateurs |
| Public cible | 18 ans et plus (évite les règles « Familles ») |
| Identifiant publicitaire | **Non** (l'autorisation est retirée de l'application) |
| Application d'actualités, gouvernementale, santé, finance | Non / aucune de ces fonctionnalités |
| Sécurité des données | Voir ci-dessous |

### Sécurité des données

- Collecte : oui. Partage avec des tiers : non. Chiffrement en transit : oui.
- Création de compte : non. Demande de suppression des données : non.
- **Activité dans l'application** : analyse, facultative.
- **Position approximative** : analyse, facultative.
- **Identifiants de l'appareil ou autres** : analyse et fonctionnement, **obligatoire**
  (le lecteur de QR, Google ML Kit, en envoie quel que soit le réglage).
- **Informations et performances (diagnostics)** : analyse, obligatoire (ML Kit).
- Informations personnelles et photos : non collectées.

Détail et sources à vérifier : `docs/release-playbook.md`, section 7.

## 5. Pays et testeurs

**Où :** Tester et publier > Tests > Test fermé > Gérer le canal.

- Onglet **Pays/régions** : ajouter des pays (tous, pour que chacun puisse tester).
- Onglet **Testeurs** : Google Groupes, `difpass-testeurs@googlegroups.com`.

## 6. Envoyer

Revenez à la release en test fermé, collez les notes de version
(`distribution/whatsnew/`), puis « Suivant » et « Envoyer pour examen ».
Le premier examen peut prendre plusieurs jours. Avec un compte personnel récent,
12 testeurs doivent ensuite rester inscrits 14 jours d'affilée avant la demande
d'accès à la production.
