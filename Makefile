.PHONY: build up down test logs deploy rollback backup restore

.env:
	cp .env.example .env

build:
	docker image inspect do01-app:v1 >/dev/null 2>&1 || docker build -t do01-app:v1 --build-arg APP_VERSION=v1 .
	docker image inspect do01-app:v2 >/dev/null 2>&1 || docker build -t do01-app:v2 --build-arg APP_VERSION=v2 --build-arg BREAK_READY=1 .

up: .env build
	bash scripts/deploy.sh $$(cat .state/current 2>/dev/null || echo v1)

deploy: .env
	bash scripts/deploy.sh $(VERSION)

rollback:
	bash scripts/rollback.sh

backup:
	bash scripts/backup.sh

restore:
	bash scripts/restore.sh $(FILE)

down:
	docker compose down

test:
	python -m pytest -q

logs:
	docker compose logs --tail=50
