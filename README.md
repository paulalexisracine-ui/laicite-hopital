# Mettre en ligne « Laïcité à l'hôpital »

L'application se compose de deux parties gratuites :

- **GitHub Pages** héberge le site, à une adresse du type `https://VOTRE-COMPTE.github.io/laicite-hopital/`.
- **Supabase** gère les comptes des agents (e-mail et mot de passe) et enregistre leur progression.

Fichiers fournis :

- `site/index.html` : l'application
- `site/config.js` : les deux réglages à renseigner
- `supabase.sql` : le script de la base de données

---

## Étape 1 : créer la base Supabase (10 minutes)

1. Créez un compte gratuit sur https://supabase.com, puis cliquez sur **New project**.
   - Nom : `laicite-hopital`
   - Mot de passe de la base : choisissez-en un et conservez-le
   - Région : **Europe (Paris ou Frankfurt)**, pour que les données restent en Europe
2. Dans le menu de gauche, ouvrez **SQL Editor**, puis **New query**. Collez tout le contenu de `supabase.sql` et cliquez sur **Run**.
3. Ouvrez **Authentication > URL Configuration** :
   - **Site URL** : l'adresse du site (étape 2), par exemple `https://VOTRE-COMPTE.github.io/laicite-hopital/`
   - **Redirect URLs** : ajoutez la même adresse
4. Ouvrez **Project Settings > API** et notez :
   - **Project URL** (`https://xxxx.supabase.co`)
   - la clé **anon public**. Elle est faite pour être publique : la sécurité repose sur les règles d'accès du script SQL.

## Étape 2 : renseigner config.js

```js
window.LAICITE_CONFIG = {
  supabaseUrl: "https://xxxx.supabase.co",
  supabaseKey: "la-clé-anon-public",
  domaineEmail: "ch-rodez.fr"   // facultatif : pour n'accepter que les adresses de l'hôpital
};
```

Si vous renseignez `domaineEmail`, mettez le même domaine dans `supabase.sql` (ligne `declare domaine text := '';`), puis relancez le script.

## Étape 3 : publier sur GitHub Pages

1. Créez un compte sur https://github.com, puis un dépôt nommé `laicite-hopital`.
2. Déposez-y `index.html` et `config.js` (bouton **Add file > Upload files**).
3. Ouvrez **Settings > Pages**, puis choisissez **Deploy from a branch**, la branche `main` et le dossier `/ (root)`.
4. Après une à deux minutes, le site est en ligne à l'adresse indiquée.

## Étape 4 : désigner les responsables de la formation

1. Créez votre propre compte sur le site.
2. Dans Supabase, ouvrez **SQL Editor** et lancez :
   ```sql
   update public.profiles set is_admin = true where email = 'votre.adresse@exemple.fr';
   ```
3. Reconnectez-vous : le lien **Suivi** apparaît en haut de la page. Il donne le tableau de suivi par agent et par service, avec un export CSV.

## Les e-mails de confirmation

À l'inscription, Supabase envoie un e-mail de confirmation. Le service gratuit est limité à quelques e-mails par heure. Pour un déploiement à tout l'hôpital, vous pouvez :

- soit brancher le serveur d'e-mails de l'hôpital (**Authentication > Emails > SMTP Settings**) ;
- soit désactiver la confirmation (**Authentication > Sign In / Providers > Email > Confirm email**), surtout si vous limitez les inscriptions au domaine de l'hôpital.

## Données personnelles (RGPD)

L'application conserve le nom, le prénom, le service, l'e-mail et les résultats de chaque agent. Avant le lancement :

- informez le DPO de l'hôpital, qui inscrira ce traitement au registre ;
- complétez le contact du DPO dans la page **Ressources** (`index.html`, cherchez « contact du DPO à compléter ») ;
- complétez aussi les contacts du référent laïcité, des RH et des aumôneries (cherchez « à compléter »).

## Passer plus tard sur l'intranet de l'hôpital

Le site se compose de simples fichiers. La DSI peut les héberger sur n'importe quel serveur web en gardant Supabase, ou remplacer Supabase par la base de données de l'hôpital.
