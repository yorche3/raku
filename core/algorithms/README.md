# Algorithms Pure — Raku

Implementaciones de la [Fase 1 — Algoritmos Puros](https://yorche3.github.io/programming_languages/ROADMAP/#fase-1--algoritmos-puros--algorithms-pure-) en **Raku**: ordenamientos elementales, estructuras de datos propias, ordenamientos óptimos y distribuidos, y búsqueda.

**ES:** Los módulos de esta fase trabajan sobre **arrays mutables**. `naive_sort` recibe un parámetro `@array`, ordena la copia local y devuelve el array; en él el caso nulo no es representable porque `@array` no admite `Nil` (el compilador rechaza la llamada). `efficient_sort` recibe un parámetro `Mu`, ordena in-place (quick, heap) o devuelve un contenedor nuevo (merge, rojo-negro) y representa la ausencia con `Nil`, distinguible de `[]`.

**EN:** The modules of this phase work on **mutable arrays**. `naive_sort` takes an `@array` parameter, sorts the local copy, and returns the array; for it the null case is not representable because `@array` does not accept `Nil` (the compiler rejects the call). `efficient_sort` takes a `Mu` parameter, sorts in place (quick, heap) or returns a new container (merge, red-black), and represents absence with `Nil`, distinguishable from `[]`.

---

## 📂 Módulos / Modules

| Módulo | Especificación | Enfoque | Tests | Estado |
|--------|---------------|---------|:-----:|:------:|
| [`naive_sort/`](naive_sort/) | [05_Naive_Sort](https://yorche3.github.io/programming_languages/core/algorithms/05_Naive_Sort/) | `prove6 -l t/` + módulo Test | 3 | ✅ |
| [`data_structures_basics/`](data_structures_basics/) | [06_Data_Structures_Basics](https://yorche3.github.io/programming_languages/core/algorithms/06_Data_Structures_Basics/) | `prove6` + módulo Test | 4 | ✅ |
| [`data_structures_advanced/`](data_structures_advanced/) | [07_Data_Structures_Advanced](https://yorche3.github.io/programming_languages/core/algorithms/07_Data_Structures_Advanced/) | `prove6` + módulo Test | 3 | ✅ |
| [`efficient_sort/`](efficient_sort/) | [08_Efficient_Sort](https://yorche3.github.io/programming_languages/core/algorithms/08_Efficient_Sort/) | `prove6` + módulo Test | 8 | ✅ |

---

## 📁 Estructura / Structure

```text
algorithms/
├── naive_sort/                      # 05_Naive_Sort
│   ├── lib/
│   │   └── NaiveSort.rakumod        # 3 funciones del contrato (is export)
│   ├── t/
│   │   └── naive_sort_tests.rakutest# 3 subtests × 7 casos
│   ├── .gitignore                   # Ignora .precomp/
│   └── README.md
├── data_structures_basics/          # 06_Data_Structures_Basics
│   ├── lib/
│   │   └── DataStructuresBasics.rakumod # 4 clases del contrato (Node, LinkedList, Stack, Queue)
│   ├── t/
│   │   ├── node-tests.rakutest
│   │   ├── linked-list-tests.rakutest
│   │   ├── stack-tests.rakutest
│   │   └── queue-tests.rakutest
│   ├── .gitignore                   # Ignora .precomp/
│   └── README.md
├── data_structures_advanced/        # 07_Data_Structures_Advanced
    ├── lib/
    │   └── DataStructuresAdvanced.rakumod # 5 clases del contrato (Node, TreeNode, BinaryTree, GraphNode, Graph)
    ├── t/
    │   ├── binary-tree-tests.rakutest
    │   ├── graph-tests.rakutest
    │   └── tree-node-tests.rakutest
    ├── .gitignore                   # Ignora .precomp/
    └── README.md
└── efficient_sort/                  # 08_Efficient_Sort
    ├── lib/
    │   └── EfficientSort.rakumod    # 4 funciones del contrato (is export) + superficie :TEST
    ├── t/
    │   └── efficient-sort-tests.rakutest # 8 subtests × casos por algoritmo e invariantes
    ├── .gitignore                   # Ignora lib/.precomp/
    └── README.md
```

---

## 🛠️ Patrón común / Common Pattern

| Característica | Descripción |
|---------------|-------------|
| **Runtime** | Rakudo (Raku v6.d), intérprete sin paso de compilación a un artefacto |
| **CLI** | `prove6 -l t/` desde la raíz del módulo (con `prove6` a secas también funciona, porque la suite usa `use lib 'lib'`) |
| **Andamiaje** | ✅ Estructura manual (`mkdir -p lib t`), la que ya usa [`foundations/numbers/`](../foundations/numbers/); no hay manifiesto de dependencias |
| **Framework de tests** | Módulo **Test**, incluido en Rakudo (`use Test;`, `plan`, `subtest`, `is-deeply`) |
| **Runner** | `prove6` (`App::Prove6`), que descubre `t/*.rakutest`; no hay archivo `run_tests` |
| **Separación** | `lib/` (módulo) ↔ `t/` (suites): el layout idiomático en lugar de `src/`+`test/` |
| **Carga del módulo** | `use lib 'lib';` + `use NaiveSort;` o `use EfficientSort;` en la suite; `efficient_sort` añade `:TEST` para la superficie de inspección |
| **Modularidad** | `unit module NaiveSort;` + `is export` en cada sub; los helpers internos no se exportan |
| **Iteración** | Bucles `for` con rangos (`..`, `..^`) y `while`; Rakudo optimiza la recursión de cola |
| **Indexación** | Directa, 0-based (`@array[$i]`), con las cotas del pseudocódigo |
| **API** | Una función por algoritmo. `naive_sort` usa `@array`; `efficient_sort` usa un parámetro `Mu` para poder recibir la ausencia |
| **Mutabilidad** | `naive_sort` ordena una copia local (sin `is rw`) y la devuelve. `efficient_sort` distingue: quick y heap mutan el `Array` recibido y devuelven esa misma identidad (`===`); merge y rojo-negro devuelven un contenedor nuevo sin tocar la entrada |
| **Naming** | `kebab-case` en el código (`selection-sort`, `red-black-tree-sort`), con el nombre `snake_case` de la especificación conservado como nombre del `subtest` y en el mensaje del contrato |
| **Nulabilidad** | `naive_sort`: un parámetro `@array` **no admite `Nil`** (error de compilación), así que el caso nulo no es representable y se omite. `efficient_sort`: el parámetro `Mu` acepta `Nil` y las cuatro operaciones devuelven `Nil` como ausencia, comprobada con `.defined` |
| **Exportación selectiva** | `is export` para la API del contrato; `is export(:TEST)` para la superficie de inspección de `efficient_sort` (`heap-build`, `sift-down`, `rb-*`), que no crece la API pública |
| **Verificación estática** | `raku -c lib/… t/…`: el compilador informa de errores y avisos |
| **Rangos** | `1..0` es un rango **vacío** en Raku; cuidado con la diferencia entre `..^` (exclusivo) y `..` (inclusivo) al traducir cotas del pseudocódigo |
| **Artefactos** | `.precomp/` y `lib/.precomp/` — ignorados por el `.gitignore` del módulo |

---

## 🚀 Compilación rápida / Quick Build

```bash
# Naive Sort Tests
cd naive_sort
prove6 -l t/

# Data Structures Basics Tests
cd ../data_structures_basics
prove6

# Data Structures Advanced Tests
cd ../data_structures_advanced
prove6

# Efficient Sort Tests
cd ../efficient_sort
prove6
```

---

## ▶️ Siguiente / Next

👉 Continúa con los módulos pendientes de esta fase en el [Roadmap](https://yorche3.github.io/programming_languages/ROADMAP/).
👉 Continue with the pending modules of this phase in the [Roadmap](https://yorche3.github.io/programming_languages/ROADMAP/).

---

*[← Volver a Core](../README.md)*

*🌐 [github.com/yorche3/programming_languages](https://github.com/yorche3/programming_languages) · [GitHub Pages](https://yorche3.github.io/programming_languages/)*
