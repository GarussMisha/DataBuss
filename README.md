# DataBuss

Шина данных для синхронизации баз данных через Apache Kafka.

## Архитектура

```mermaid
flowchart LR
    subgraph SourceDB["БД-источник"]
        direction TB
        T["Таблица"]
        M["MLOG / CDC"]
    end
    
    subgraph Kafka["Kafka"]
        K["Topic"]
    end
    
    subgraph TargetDB["БД-приёмник"]
        direction TB
        T2["Таблица"]
    end
    
    T -->|MLOG/CDC| M
    M -->|Input-integration| K
    K -->|Output-integration| T2
```

- **Input-integration** — чтение изменений из источника через MLOG (Oracle) или триггеры (MS SQL / Postgres), отправка в Kafka
- **Output-integration** — потребление из Kafka, применение изменений в БД-приёмнике.

## Тестовый стенд

Проект включает тестовый стенд из **3 баз данных PostgreSQL 16** для отладки интеграций. Запускается через Docker Compose:

```bash
docker compose -f DataBase/docker-compose.db.yaml up -d
```

| # | Сервис | Папка | Порт | Роль |
|---|--------|-------|------|------|
| 1 | `source-db001` | `DataBase/source/` | 5432 | БД-источник |
| 2 | `target-db001` | `DataBase/target/` | 5433 | БД-приёмник #1 |
| 3 | `target-db002` | `DataBase/target/` | 5434 | БД-приёмник #2 |

Инициализация схем и данных:
- `DataBase/source/init/` — SQL-скрипты для источника (01-init.sql, 02-data.sql)
- `DataBase/target/init/` — SQL-скрипты для приёмников (target-init.sql)

### Структура

```
DataBase/
├── docker-compose.db.yaml   # Описание 3 БД (PostgreSQL 16)
├── source/                  # БД-источник
│   ├── init/                # Инициализация (схема + данные)
│   └── source-data001/      # Volume данных
└── target/                  # БД-приёмники
    ├── init/                # Инициализация (схема + данные)
    ├── target-data001/      # Volume данных (target-db001)
    └── target-data002/      # Volume данных (target-db002)
```

### Схемы таблиц

#### customer — Пользователи, клиенты
| Поле | Описание |
|------|----------|
| CUSTOMER_ID | Первичный ключ |
| name | Имя |
| phone | Телефон |
| email | Email |
| start_time | Дата начала |
| end_time | Дата окончания |

#### order — Заказы
| Поле | Описание |
|------|----------|
| ORDER_ID | Первичный ключ |
| customer_id | Внешний ключ на customer |
| amount | Сумма |
| status | Статус |
| create_dt | Дата создания |

#### product — Товары
| Поле | Описание |
|------|----------|
| PRODUCT_ID | Первичный ключ |
| name | Название |
| price | Цена |
| remains | Остаток |



