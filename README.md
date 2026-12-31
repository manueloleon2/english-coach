# Linguo Vox Lab

App personal para practicar inglés, italiano y portugués hablando, escuchando y corrigiendo la gramática.
Funciona **local y gratis**: una sola página HTML + [Ollama](https://ollama.com) en tu propio computador. No usa APIs de pago ni envía tus datos a internet.

## Qué incluye
- **Habla conmigo**: conversación libre por voz, con nivel que sube solo.
- **Practica conmigo**, **Lección**, **Test**: corrección de gramática y repaso de tus errores.
- **Escúchame**: audios por nivel y tema, con quiz.
- **¿Qué aprendiste hoy?** y **Progreso**.

## Requisitos
- Windows 10/11 (también Mac) y Google Chrome o Edge.
- [Ollama](https://ollama.com/download) instalado.
- Mejor con tarjeta gráfica NVIDIA. Solo con CPU funciona, pero más lento (`ollama ps` muestra si usa GPU o CPU).

## Instalación en Windows
1. Instala Ollama y, en una ventana `cmd`, ejecuta: `ollama pull gemma4:e4b` (unos 5.5 GB).
2. Descarga este repositorio (botón verde **Code → Download ZIP**) y descomprímelo en una carpeta fija, por ejemplo `Documentos\LinguoVox`.
3. Haz doble clic en `crear_acceso_directo.bat`. Crea el icono **Linguo Vox Lab** en el Escritorio.
4. Abre el icono. Se abre la app en su propia ventana. No cierres la ventana negra del servidor mientras la uses.
5. La primera vez, en el micrófono elige **Permitir mientras visito el sitio**.
6. En **Ajustes → Probar conexión** comprueba que conecta con la IA.

## Tu progreso
Se guarda en el navegador, en la dirección `localhost:8000`. Para pasarlo a otro PC: **Ajustes → Exportar** y, en el otro, **Ajustes → Importar**.
Las copias `.json` contienen tu progreso personal: **no las subas a GitHub**.

## Archivos
| Archivo | Para qué sirve |
|---|---|
| `linguo_vox_lab.html` | La app (versión de escritorio, barra lateral) |
| `servidor.ps1` | Servidor local con PowerShell (no necesita Python) |
| `abrir_app_sin_python.bat` | Enciende el servidor y abre la app |
| `version.json` | Número de la última versión (para el aviso de actualización) |
| `crear_acceso_directo.bat` + `linguo_vox.ico` | Crea el icono en el Escritorio |

## Actualizaciones
La app avisa con una barra verde cuando hay una versión nueva en GitHub (también en **Ajustes → Buscar actualización**). El botón **Actualizar ahora** descarga el `.html` nuevo y recarga la app (deja una copia `.bak`).
Para publicar una versión: sube el `linguo_vox_lab.html` nuevo **y** `version.json` (con el número de versión nuevo) al repositorio. El repositorio debe ser público.

## Notas
- Es para uso personal. No expongas Ollama en redes públicas o de oficina.
- El servidor solo escucha en `localhost`.
