# AGENTS.md — TurnoClase Backend

> **Fuente de verdad funcional:** el store `turnoclase-specs` vive en `../specs/` (`openspec store list`).
> Los specs de este repo son:
> - `../specs/openspec/specs/generacion-de-codigos/spec.md` (contrato de la Cloud Function `nuevoCodigo`)
> - `../specs/openspec/specs/modelo-de-datos/spec.md` (esquema de Firestore, incluida `total/aulas`)
>
> **La spec manda**: si el código y la spec difieren, primero se corrige la spec (o se crea una
> tarea de change) y después el código.

## Descripción del repositorio

Backend de TurnoClase implementado como Firebase Cloud Functions (v2). Expone la función HTTPS callable
`nuevoCodigo` que genera códigos únicos de aula para que los profesores los compartan con sus alumnos.

## Función principal

**`nuevoCodigo`** (`functions/index.js`)

- Región: `europe-west1`
- Requiere App Check válido (rechaza llamadas no verificadas)
- Incrementa el contador global en Firestore (`total/aulas`) dentro de una transacción y lo codifica con
  **Sqids** (`minLength: 5`, alphabet `'123456789BCDFGHJKLNPQRSTVXYZ'`)
- Retorna `{ codigo: "XXXXX" }` o `{ codigo: "?" }` en caso de error

## Stack tecnológico

- **Runtime:** Node.js 22
- **Framework:** Firebase Functions v2 (`firebase-functions`) + Firebase Admin SDK
- **Base de datos:** Firestore
- **Generación de códigos:** Sqids (`sqids`)
- **Despliegue:** Firebase CLI, dockerizado para el entorno local
- **Automatización local:** `make` + Docker Compose

## Comandos habituales

Todos los comandos se ejecutan desde la raíz del repositorio mediante `make`:

```bash
make build      # Construye la imagen Docker
make workspace  # Abre una shell dentro del contenedor
make update     # Actualiza dependencias npm y genera commit automático
make deploy     # Compila y despliega las funciones en Firebase (proyecto turnoclase-eu)
make clean      # Elimina contenedores y volúmenes Docker
```

### Sin Docker (desde `functions/`)

```bash
npm install          # Instalar dependencias
npm run serve        # Servidor local (emulador Firebase)
npm run deploy       # Despliegue directo
npm run logs         # Ver logs de Cloud Functions
```

## Emuladores de Firebase (flujo de tests)

Para el flujo de tests auténtico (unitarios y feature tests de las apps Android/iOS/Vue) hay que arrancar
la suite de emuladores de Firebase en local — Auth, Firestore y Functions — **nunca** contra el proyecto
de producción.

**Comando** (desde la raíz de `backend/`):

```bash
firebase emulators:start --only auth,firestore,functions
```

**Puertos**: Auth `9099`, Firestore `8080`, Functions `5001`, UI `4000` (`http://127.0.0.1:4000/`).

**Precondiciones**:

- `firebase-tools` instalado (`npm install -g firebase-tools` o `npx firebase-tools`).
- Dependencias de `functions/` instaladas (`cd functions && npm install`).
- La versión de Node usada por la CLI no tiene por qué ser exactamente la de `functions/` (la CLI advierte y
  sigue, pero el comportamiento de producción se valida con Node 22 vía `make deploy`).

El comando anterior se verifica arrancando la suite y comprobando que cada puerto responde
(`curl http://127.0.0.1:9099/`, `...:8080/`, `...:5001/`, `...:4000/`).

## Estructura del repositorio

```
backend/
├── Makefile                # Automatización con Docker
├── Dockerfile              # Imagen con Node + Firebase CLI
├── docker-compose.yml      # Servicio "node" para dev/deploy
├── firebase.json           # Configuración de Firebase (functions)
├── .firebaserc             # Proyecto Firebase activo (turnoclase-eu)
├── env-example             # Variables de entorno requeridas (copiar a .env)
└── functions/
    ├── index.js            # Código de las Cloud Functions
    └── package.json        # Dependencias Node.js
```

## Convenciones

- Todo el código de las funciones reside en `functions/index.js`.
- Las variables de entorno sensibles van en `.env` (excluido de git); usar `env-example` como plantilla.
  **`.env` no se lee ni se enseña su contenido.**
- Toda nueva función debe requerir App Check (`enforceAppCheck: true`) y desplegarse en `europe-west1`.
- El proyecto Firebase de producción es `turnoclase-eu`.

## Commits

- Mensaje en español, en imperativo y conciso.
- Un commit por característica o cambio cohesionado.
- No incluir `node_modules/`, `.env` ni ficheros generados.

## Consideraciones para agentes

- No modificar `functions/node_modules/` directamente; usar `npm update` o `make update`.
- El contador de Firestore `total/aulas` es el estado global de producción; no resetearlo en pruebas.
- Al añadir nuevas funciones, seguir el mismo patrón que `nuevoCodigo`: `onCall` con `enforceAppCheck` y región europea.
- Antes de desplegar, verificar que el emulador local funciona (`make workspace` + `npm run serve`).
- Al modificar la función `nuevoCodigo`, sincronizar `../specs/openspec/specs/generacion-de-codigos/spec.md` en el mismo commit.
