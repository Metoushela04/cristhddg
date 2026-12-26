# life chris - Suivi de dépenses

## Obtenir l'APK
1. Créer un dépôt GitHub et y envoyer tout le contenu de ce dossier (y compris `.github`).
2. Onglet **Actions** > **Build APK** (la branche doit s'appeler `main`).
3. À la fin, télécharger **Chistiant-APK**, dézipper, installer `app-release.apk`.

## Clé de signature (à faire avant de donner l'application)
Sans elle, chaque build est signé différemment : il faut désinstaller pour mettre à jour,
ce qui efface les données.

    keytool -genkeypair -v -keystore chistiant.keystore -storepass android -keypass android \
      -alias androiddebugkey -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Chistiant"
    base64 -w0 chistiant.keystore

Copier le résultat dans Settings > Secrets and variables > Actions > `KEYSTORE_BASE64`.
Garder le fichier en lieu sûr et ne jamais le mettre dans le dépôt.
Cette méthode convient à une distribution directe de l'APK, pas au Play Store.

Polices Poppins et Lora : licence SIL Open Font License.
