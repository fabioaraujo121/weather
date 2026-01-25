.PHONY: up down restart prune ssh

build:
	docker compose build

up:
	docker compose up

down:
	docker compose down

restart:
	docker compose down && docker compose up

prune:
	docker compose down -v --rmi all --remove-orphans

ssh:
	docker compose exec web bash
