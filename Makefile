help: _header
	${info }
	@echo Opciones:
	@echo --------------------
	@echo build
	@echo workspace
	@echo emulator
	@echo update
	@echo deploy
	@echo clean
	@echo --------------------

_header:
	@echo --------------------
	@echo TurnoClase - Backend
	@echo --------------------

build:
	@docker compose build --pull

workspace:
	@docker compose run -q --rm node /bin/bash

emulator:
	@docker compose run -q --rm --service-ports node /bin/sh -c 'firebase emulators:start --only auth,firestore,functions'

update:
	@docker compose run -q --rm node /bin/sh -c 'cd functions && npm update && npm install firebase-functions@latest firebase-admin@latest --save'
	@echo Generando commit...
	@sleep 5
	@git commit -a -m "Actualización de dependencias"

deploy:
	@docker compose run -q --rm --service-ports node /bin/sh -c 'firebase login && firebase use turnoclase-eu && firebase deploy --only functions'

clean:
	@docker compose down -v --remove-orphans
