# FF SENSI LAB — proyecto Flutter

Este es el proyecto fuente inicial multiplataforma para Android e iOS.

## Qué incluye
- Interfaz oscura azul con pestañas Sensi, Optimizar, Jugar y Guardadas.
- Generador orientativo de sensibilidad y tamaño calculado del botón.
- Guardado local de configuraciones.
- Recomendaciones de optimización seguras.
- Enlaces a las fichas oficiales de Google Play.

## Importante sobre optimización
Una app normal no puede liberar arbitrariamente la RAM de otras apps, enfriar físicamente el teléfono ni modificar la red Wi-Fi sin permisos y APIs específicas. La pantalla Optimizar ofrece recomendaciones seguras; no simula que ha hecho cambios.

## Abrir el proyecto
1. Instala Flutter SDK en un entorno de desarrollo compatible.
2. En la carpeta del proyecto ejecuta `flutter pub get`.
3. Para Android: `flutter run` o `flutter build apk`.
4. Para iOS se necesita macOS con Xcode para compilar y firmar la app. Para instalar/publicar en iPhone se requiere el proceso de firma de Apple.

## Desde un teléfono Android
Puedes editar archivos desde un editor compatible o un entorno cloud de desarrollo, pero la compilación iOS requiere un servicio macOS/Xcode. Este ZIP es el código fuente; todavía no es un APK ni un IPA instalado.
