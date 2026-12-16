# Firmar el APK con GitHub Actions

## 1. Crear tu clave de firma (una sola vez, guárdala bien)

    keytool -genkeypair -v -keystore lawawabby.keystore -alias lawawabby \
      -keyalg RSA -keysize 2048 -validity 10000

Si la pierdes no podrás actualizar la app con la misma firma.

Conviértela a texto:

    base64 -w0 lawawabby.keystore      # Linux
    base64 -i lawawabby.keystore       # macOS

## 2. Secrets en GitHub
Repo > Settings > Secrets and variables > Actions > New repository secret:

| Nombre | Valor |
|---|---|
| KEYSTORE_BASE64 | el texto base64 del paso anterior |
| KEYSTORE_PASSWORD | contraseña del keystore |
| KEY_ALIAS | lawawabby |
| KEY_PASSWORD | contraseña de la clave (si es la misma, déjala igual) |

## 3. Compilar
Cada push a main/master lanza el workflow. También: pestaña Actions > "Build y firma APK" > Run workflow.
El APK firmado queda en el artefacto "LaWawaBby-apk" al final de la ejecución.

Sin secrets el workflow firma con una clave de prueba (sirve para instalar y probar).
