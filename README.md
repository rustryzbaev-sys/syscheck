# syscheck

Небольшая bash-утилита для вывода информации о системе (macOS / Linux) в формате text или JSON.

## Требования

- bash (не zsh)
- для тестов: [bats-core](https://github.com/bats-core/bats-core) и `jq`

## Использование

```bash
# text-формат (по умолчанию)
./syscheck.sh

# JSON
./syscheck.sh --format json

# неизвестный формат → exit code 1
./syscheck.sh --format xml
echo $?  # 1
```

## Выводимые поля

| Поле         | Источник                              |
|--------------|----------------------------------------|
| hostname     | `hostname`                            |
| macOS        | `sw_vers -productVersion`, на Linux — «not macOS» |
| architecture | `uname -m`                              |
| disk_free    | `df -h /` (свободное место на `/`)     |
| homebrew     | версия brew, если установлен            |
| python3      | версия python3, если установлен         |
| node         | версия node, если установлен             |

Если инструмент не установлен, выводится `not installed`.

## Тесты

```bash
bats tests/
```

Тесты проверяют:

- text-формат содержит все 7 ключей
- JSON-формат валиден (`jq .`)
- JSON содержит ожидаемые ключи
- неизвестный формат → exit code 1

## CI

GitHub Actions (`.github/workflows/ci.yml`) запускает тесты на `ubuntu-latest` и `macos-latest` при каждом push и pull request в `main`.

## Структура проекта

```
syscheck.sh              # основной скрипт
tests/test_syscheck.bats # тесты bats
.github/workflows/ci.yml # CI
```