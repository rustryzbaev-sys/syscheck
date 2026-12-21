# AGENT.md — Syscheck CLI

## Цель
Создать bash-утилиту `syscheck.sh`, которая выводит информацию о системе macOS
в формате text или json. Проект должен иметь тесты и CI.

## Требования
0. Все рассуждения и ответы пиши на русском языке
1. Скрипт `syscheck.sh` на bash (не zsh, не Python).
2. Поддерживает флаг `--format text` (по умолчанию) и `--format json`.
3. Выводит 7 полей:
   - hostname
   - macOS version (sw_vers -productVersion; на Linux — "not macOS")
   - architecture (uname -m)
   - free disk space (df -h /)
   - Homebrew version (если установлен, иначе "not installed")
   - Python3 version (если установлен, иначе "not installed")
   - Node version (если установлен, иначе "not installed")
4. Exit code 0 при успехе, 1 при ошибке (неизвестный формат).
5. Тесты в `tests/test_syscheck.bats` (bats-core):
   - text-формат содержит все ключи
   - json-формат валиден (jq .)
   - неизвестный формат → exit code 1
6. CI в `.github/workflows/ci.yml`:
   - запускается на ubuntu-latest и macos-latest
   - устанавливает bats
   - запускает тесты

## Пошаговый план
1. Создать `syscheck.sh` с базовым выводом (text).
2. Добавить `--format json`.
3. Добавить обработку ошибок (неизвестный флаг → exit 1).
4. Написать `tests/test_syscheck.bats`.
5. Запустить `bats tests/` локально.
6. Создать `.github/workflows/ci.yml`.
7. Закоммитить, запушить, проверить CI.
8. Обновить `README.md`.

## Ограничения
- Не использовать внешние API.
- Не коммитить секреты.
- Скрипт должен работать на macOS и Ubuntu (для CI).
  На Ubuntu: `sw_vers` отсутствует → выводить "not macOS".
- Не больше 200 строк на файл.

## Критерий готовности
- `./syscheck.sh` выводит текст с 7 полями.
- `./syscheck.sh --format json | jq .` — валидный JSON.
- `./syscheck.sh --format xml` → exit 1.
- `bats tests/` — все тесты зелёные.
- CI на GitHub — зелёный на ubuntu и macos.
