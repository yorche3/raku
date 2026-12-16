# Efficient Sort — Raku

Implementación de la especificación [08_Efficient_Sort](../../../../docs/core/algorithms/08_Efficient_Sort.md) en **Raku**, con el módulo **Test** (incluido en Rakudo) como framework de pruebas unitarias y **prove6** (`App::Prove6`) como runner.

El módulo implementa manualmente cuatro ordenamientos por comparación: Quick Sort (partición de Hoare), Merge Sort (top-down estable), Heap Sort (max-heap plano con `sift_down` iterativo) y ordenamiento mediante un árbol rojo-negro LLRB 2-3 con contador de duplicados. No se delega el ordenamiento ni el árbol balanceado en la biblioteca estándar.

---

## 📂 Archivos y estructura / Files & Structure

| Archivo / Directory | Propósito / Purpose |
|---|---|
| [`lib/EfficientSort.rakumod`](lib/EfficientSort.rakumod) | Módulo `EfficientSort`: las cuatro operaciones del contrato, el nodo propio `RedBlackNode`, el tipo `RBTree` y las ayudas de paso/inspección (Vía B). |
| [`t/efficient-sort-tests.rakutest`](t/efficient-sort-tests.rakutest) | Suite única con grupos lógicos por algoritmo, invariantes del heap e invariantes del árbol rojo-negro. |
| [`.gitignore`](.gitignore) | Archivos generados excluidos (`lib/.precomp/`). |
| [`README.md`](README.md) | Documentación de Nivel 3 del módulo. |

**Estructura de directorios real / Real directory structure:**

```text
efficient_sort/
├── lib/
│   └── EfficientSort.rakumod
├── t/
│   └── efficient-sort-tests.rakutest
├── .gitignore
└── README.md
```

> **ES:** La especificación propone `src/` + `test/` con `run_tests.ext`. En Raku se traduce a **`lib/` + `t/`**, el layout que `prove6` descubre por defecto, y el runner es `prove6` en lugar de un `run_tests` propio. La desviación está justificada en _Adaptaciones idiomáticas_.
> **EN:** The specification proposes `src/` + `test/` with `run_tests.ext`. In Raku this becomes **`lib/` + `t/`**, the layout `prove6` discovers by default, and the runner is `prove6` instead of a bespoke `run_tests`. The deviation is justified under _Idiomatic adaptations_.

## 🛠️ Enfoque y construcción / Approach & Build

**ES:** El proyecto se escribió manualmente, sin andamiaje generado. `lib/EfficientSort.rakumod` declara `unit module EfficientSort` y exporta las cuatro funciones con `is export`; las ayudas de prueba (heap y árbol) se exportan con `is export(:TEST)` y solo se cargan con `use EfficientSort :TEST`. La suite usa `use lib 'lib'` y `use EfficientSort :DEFAULT, :TEST`.

**EN:** The project was written by hand, with no generated scaffolding. `lib/EfficientSort.rakumod` declares `unit module EfficientSort` and exports the four functions with `is export`; the test helpers (heap and tree) are exported with `is export(:TEST)` and are loaded only through `use EfficientSort :TEST`. The suite uses `use lib 'lib'` and `use EfficientSort :DEFAULT, :TEST`.

### Inicialización / Initialization

```bash
mkdir -p raku/core/algorithms/efficient_sort/{lib,t}
```

No hay manifiesto (`META6.json`) ni dependencias externas de ejecución: Rakudo resuelve el módulo con `-Ilib` / `use lib 'lib'`.

## 📄 Configuración clave / Key Configuration

**ES:** No se requieren archivos de build ni manifiestos. La configuración se reduce a dos convenciones de Raku:

- **Carpeta de módulos:** `lib/`, añadida a la ruta de búsqueda con `-Ilib` (CLI) o `use lib 'lib'` (suite).
- **Exportación selectiva:** `is export` para la API del contrato e `is export(:TEST)` para la superficie de prueba, de modo que la API pública de dominio no crece.

**EN:** No build files or manifests are required. Configuration reduces to two Raku conventions:

- **Module folder:** `lib/`, added to the search path with `-Ilib` (CLI) or `use lib 'lib'` (suite).
- **Selective export:** `is export` for the contract API and `is export(:TEST)` for the test surface, so the public domain API does not grow.

## 🚀 Compilación y ejecución / Build & Run

### Requisitos / Requirements

- **Rakudo** (`raku` v2026.07 o compatible).
- **prove6** (`App::Prove6` 0.0.18 o compatible; `TAP` 0.3.15 en esta ejecución).

```bash
# Verificación estática / Static check
raku -c -Ilib lib/EfficientSort.rakumod
raku -c -Ilib t/efficient-sort-tests.rakutest

# Ejecutar las pruebas / Run tests
prove6
```

**Salida real / Actual output:**

```text
$ raku -c -Ilib lib/EfficientSort.rakumod
Syntax OK
$ raku -c -Ilib t/efficient-sort-tests.rakutest
Syntax OK
$ prove6
t/efficient-sort-tests.rakutest .......................................................................... ok
All tests successful.
Files=1, Tests=8,  0 wallclock secs
Result: PASS
```

> **ES:** `Tests=8` son los ocho subtests de nivel superior: cuatro grupos `"<algoritmo> sorting and ownership"` (uno por función del contrato), uno de invariantes del heap, uno de invariantes del árbol, uno de aislamiento entre árboles y uno de estructura de nodos. Cada uno planifica sus propios subtests y aserciones; el detalle de la correspondencia caso → prueba está en _Cobertura de pruebas_.
> **EN:** `Tests=8` are the eight top-level subtests: four `"<algorithm> sorting and ownership"` groups (one per contract function), one heap-invariant group, one tree-invariant group, one tree-isolation group, and one node-structure group. Each plans its own subtests and assertions; the case → test mapping is detailed under _Test coverage_.

## 🧠 Algoritmos y operaciones / Algorithms & Operations

| Operación / Operation | Entrada → salida / Input → output | Complejidad / Complexity | Notas / Notes |
|---|---|---|---|
| `quick-sort($arr)` | `Array de Int \| Nil → Array de Int \| Nil` | `O(n log n)` promedio, `O(n²)` peor; pila `O(log n)` | Hoare con pivote en el índice central; **in-place**: devuelve el mismo `Array` (`===`). |
| `merge-sort($arr)` | `Array de Int \| Nil → Array de Int \| Nil` | `O(n log n)` en todos los casos; buffer `O(n)` | Top-down estable (la izquierda gana en igualdad); devuelve un `Array` nuevo y no altera la entrada. |
| `heap-sort($arr)` | `Array de Int \| Nil → Array de Int \| Nil` | `O(n log n)` peor; `O(1)` auxiliar | Max-heap plano sobre el propio `Array`, construcción bottom-up `O(n)` y `sift_down` iterativo; **in-place**. |
| `red-black-tree-sort($arr)` | `Array de Int \| Nil → List de Int \| Nil` | Construcción `O(n log(d + 1))`, emisión `Θ(n)`; árbol `O(d)` nodos | LLRB 2-3 persistente con contador por clave; devuelve una `List` nueva y no altera la entrada. |

**ES:** `d` es el número de claves distintas y `n` el de valores insertados. Las cotas suponen comparaciones y operaciones de almacenamiento de coste constante. En Raku los `Array` son mutables y se pasan por referencia, de modo que quick y heap ordenan el contenedor recibido y devuelven esa misma identidad; merge y rojo-negro construyen contenedores nuevos. El árbol rojo-negro se emite como `List`, secuencia inmutable de Raku.

**EN:** `d` is the number of distinct keys and `n` the number of inserted values. The bounds assume constant-cost comparisons and storage operations. In Raku `Array`s are mutable and passed by reference, so quick and heap sort the received container and return that same identity; merge and red-black build new containers. The red-black tree is emitted as a `List`, Raku's immutable sequence.

### Quick Sort: separar antes de ordenar / Separate before sorting

**ES:** La partición de Hoare no coloca el pivote en su posición final: mantiene una región izquierda con valores `<= pivot`, una derecha con valores `>= pivot` y una región pendiente en medio. Los dos índices avanzan, intercambian lo que está en el lado equivocado y vuelven a avanzar incluso en igualdad, por lo que los duplicados no detienen el proceso. Cuando se cruzan, `j` es una frontera con `low <= j < high`: todo lo izquierdo es `<=` todo lo derecho, así que las dos partes se ordenan por separado y no hace falta fusionarlas. El pivote se toma del índice central y se vuelve a elegir en cada subproblema.

**EN:** Hoare's partition does not place the pivot at its final position: it keeps a left region with values `<= pivot`, a right region with values `>= pivot`, and a pending region between them. Both indices advance, swap whatever is on the wrong side, and advance again even on equality, so duplicates cannot stall the process. When they cross, `j` is a boundary with `low <= j < high`: everything on the left is `<=` everything on the right, so both parts are sorted separately and no merge is needed. The pivot is taken from the middle index and chosen anew for each subproblem.

**ES:** La invariante del rango es «`[low, j]` y `[j + 1, high]` cubren el rango y todo valor izquierdo es `<=` todo valor derecho». Cada llamada reduce el tamaño del subproblema, por lo que se llega a cero o un elemento. Para acotar la pila, `quick-sort-range` recurre solo la partición menor e itera sobre la mayor: la profundidad es `O(log n)`. Ejemplo razonado: `[2, 3, 1]` elige el pivote `3` (índice 1); tras la partición queda `[2, 1 | 3]` y solo se ordena `[2, 1]`, que produce `[1, 2]`; la concatenación lógica `[1, 2] + [3]` ya está ordenada. El coste real es una partición `O(n)` por nivel; con divisiones comparables hay `log₂ n` niveles (`O(n log n)`), y una parte de tamaño `n - 1` repetida acumula `O(n²)`.

**EN:** The range invariant is “`[low, j]` and `[j + 1, high]` cover the range and every left value is `<=` every right value.” Each call shrinks the subproblem, so zero or one element is reached. To bound the stack, `quick-sort-range` recurses only on the smaller partition and iterates over the larger: depth is `O(log n)`. Worked example: `[2, 3, 1]` picks pivot `3` (index 1); after partitioning it becomes `[2, 1 | 3]` and only `[2, 1]` is sorted, yielding `[1, 2]`; the logical concatenation `[1, 2] + [3]` is already sorted. Actual cost is one `O(n)` partition per level; comparable splits give `log₂ n` levels (`O(n log n)`), while a repeated `n - 1` part accumulates `O(n²)`.

### Merge Sort: ordenar antes de unir / Sort before joining

**ES:** Merge no adivina un pivote: divide por tamaño hasta partes trivialmente ordenadas y resuelve el problema de unir dos secuencias ya ordenadas. Entre las dos cabezas, la menor es el menor valor pendiente global, porque cada cabeza es el mínimo de su parte. La invariante de fusión dice que la salida escrita está ordenada y contiene exactamente los elementos consumidos; tomar la menor cabeza conserva ambas propiedades y agotar las dos partes prueba orden y multiplicidad.

**EN:** Merge does not guess a pivot: it divides by size down to trivially sorted pieces and solves joining two already sorted sequences. Of the two heads, the smaller is the global remaining minimum, since each head is its own part's minimum. The merge invariant says the written output is ordered and contains exactly the consumed items; taking the smaller head preserves both properties, and exhausting both parts proves order and multiplicity.

**ES:** `merge-combine` compara `@left[$i] <= @right[$j]`, de modo que en igualdad gana la izquierda y la fusión es estable. `merge-sorted` divide con `$mid = elems div 2` y reconstruye con un `Array` nuevo en cada nivel; el caso base también devuelve un `Array` nuevo, incluso para cero o un elemento. Ejemplo razonado: `[4, 1, 3, 2]` se divide en `[4, 1]` y `[3, 2]`, que se ordenan a `[1, 4]` y `[2, 3]`; la fusión elige `1`, `2`, `3`, `4`. Cada nivel consume `O(n)` valores y hay `O(log n)` niveles con independencia del orden inicial; el buffer auxiliar añade `O(n)` memoria. La salida real del módulo coincide: `merge-sort([4, 1, 3, 2])` devuelve `[1, 2, 3, 4]` sin modificar la entrada.

**EN:** `merge-combine` compares `@left[$i] <= @right[$j]`, so ties prefer the left and the merge is stable. `merge-sorted` splits with `$mid = elems div 2` and rebuilds a new `Array` at each level; the base case also returns a new `Array`, even for zero or one element. Worked example: `[4, 1, 3, 2]` splits into `[4, 1]` and `[3, 2]`, sorted to `[1, 4]` and `[2, 3]`; the merge picks `1`, `2`, `3`, `4`. Each level consumes `O(n)` values and there are `O(log n)` levels regardless of input order; the auxiliary buffer adds `O(n)` memory. The module's real output matches: `merge-sort([4, 1, 3, 2])` returns `[1, 2, 3, 4]` without modifying the input.

### Heap Sort: conservar solo el orden necesario / Retain only the needed order

**ES:** El heap no ordena todos los valores entre sí: solo garantiza que cada padre sea `>=` sus hijos. Por transitividad la raíz es un máximo global, y los hermanos no tienen orden obligatorio. El árbol es completo, lo que permite guardarlo implícitamente en el `Array` sin objetos `Node`, con hijos en `2i + 1` y `2i + 2`; así el acceso y el intercambio son `O(1)`. `sift_down` recibe subárboles hijos que ya son heaps; si el padre es menor que el **mayor** de sus hijos, intercambiarlos repara ese nivel y deja el posible defecto solo más abajo. Elegir el menor no lo garantizaría. La construcción `heap-build` empieza en `(n div 2) - 1` y sube, de modo que los hijos ya están preparados; su coste es `O(n)` por la suma de alturas, no `n log n`.

**EN:** A heap does not order all values against one another: it only ensures each parent is `>=` its children. By transitivity the root is a global maximum, and siblings need no particular order. The tree is complete, so it can be stored implicitly in the `Array` with no `Node` objects, children at `2i + 1` and `2i + 2`; access and swapping are therefore `O(1)`. `sift_down` receives child subtrees that are already heaps; if the parent is smaller than the **larger** child, swapping repairs that level and leaves any defect only below. Choosing the smaller child would not guarantee it. `heap-build` starts at `(n div 2) - 1` and moves up, so children are ready when needed; its cost is `O(n)` by the height-weighted sum, not `n log n`.

**ES:** Al ordenar, se intercambia la raíz máxima con el último elemento activo y se reduce el heap. La invariante es «prefijo `[0, n)` es un heap, sufijo `[n, elems)` está ordenado y todo valor del prefijo es `<=` todo valor del sufijo». Cada extracción desciende a lo sumo la altura (`O(log n)`) y hay `O(n)` extracciones. Ejemplo razonado con la salida real: `heap-build([2, 1, 3])` produce `[3, 1, 2]` (raíz máxima, hijos sin orden entre sí); `heap-sort([2, 1, 3])` intercambia `3` al final, repara `[2, 1]` y termina en `[1, 2, 3]`. No se usa in-order: el heap `[3, 1, 2]` daría `1, 3, 2`.

**EN:** While sorting, the maximum root is swapped with the last active item and the heap shrinks. The invariant is “prefix `[0, n)` is a heap, suffix `[n, elems)` is sorted, and every prefix value is `<=` every suffix value.” Each extraction descends at most the height (`O(log n)`) and there are `O(n)` extractions. Worked example from real output: `heap-build([2, 1, 3])` produces `[3, 1, 2]` (maximum root, siblings unordered); `heap-sort([2, 1, 3])` swaps `3` to the end, repairs `[2, 1]`, and ends at `[1, 2, 3]`. In-order is not used: heap `[3, 1, 2]` would yield `1, 3, 2`.

### Rojo-negro y LLRB: ordenar enlaces sin formar una cadena / Order links without forming a chain

**ES:** Un ABB impone orden entre subárboles, pero una secuencia creciente puede convertirlo en una cadena y costar `O(n²)`. El rojo-negro añade reglas que acotan la altura: los caminos tienen la misma altura negra y no hay dos rojos encadenados, así que un camino tiene como máximo el doble de pasos que su altura negra y la altura es `O(log(d + 1))` con `d` claves distintas. La variante LLRB 2-3 interpreta un enlace rojo izquierdo como la unión de dos nodos binarios en un nodo lógico de dos claves, como en un árbol 2-3; los enlaces negros separan esos nodos lógicos. Insertar rojo conserva la altura negra aunque cree temporalmente un enlace derecho rojo o dos rojos seguidos; rotar izquierda normaliza el enlace derecho, rotar derecha reorganiza dos rojos izquierdos y cambiar colores divide un nodo lógico temporal y propaga la reparación hacia arriba. Terminada la inserción, `rb-insert` pinta la raíz de negro.

**EN:** A BST orders subtrees, but increasing input can turn it into a chain costing `O(n²)`. Red-black rules bound height: paths have equal black height and no two reds are chained, so a path has at most twice its black height in steps and height is `O(log(d + 1))` for `d` distinct keys. The LLRB 2-3 variant treats a red left link as joining two binary nodes into a logical two-key node, as in a 2-3 tree; black links separate those logical nodes. Inserting red preserves black height though it may temporarily create a red right link or consecutive reds; left rotation normalizes the right link, right rotation reorganizes two left reds, and colour flipping splits a temporary logical node and propagates repair upward. Once insertion completes, `rb-insert` blackens the root.

**ES:** `RedBlackNode` es un nodo propio con `key`, `count`, `is-red`, `left` y `right`; no se importa de otro módulo. Cada clave distinta crea un nodo y un duplicado solo incrementa `count`, de modo que el recorrido in-order emite la clave tantas veces como se insertó. Las rotaciones y el cambio de colores reconstruyen el camino y comparten los subárboles intactos; el orden ABB se conserva porque las claves mantienen la misma secuencia in-order aunque cambien sus padres. Ejemplo razonado con la salida real: insertar `1` y luego `2` deja raíz negra `2` con hijo izquierdo rojo `1`; insertar `3` produce raíz negra `2` con dos hijos negros `1` y `3`. Reinsertar `2` tres veces emite `(2, 2, 2)`. Construir cuesta `O(n log(d + 1))`; emitir cuesta `Θ(n)`, no `O(log n)`.

**EN:** `RedBlackNode` is the module's own node with `key`, `count`, `is-red`, `left`, and `right`; it is not imported from another module. Each distinct key creates a node and a duplicate only increments `count`, so the in-order traversal emits the key as many times as it was inserted. Rotations and colour flipping rebuild the path and share untouched subtrees; BST order is preserved because keys keep the same in-order sequence even when parents change. Worked example from real output: inserting `1` then `2` yields black root `2` with red left child `1`; inserting `3` yields black root `2` with black children `1` and `3`. Reinserting `2` three times emits `(2, 2, 2)`. Construction costs `O(n log(d + 1))`; emission costs `Θ(n)`, not `O(log n)`.

### Por qué «eficiente» / Why “efficient”

**ES:** Con `n` valores distintos hay `n!` órdenes posibles y una decisión binaria por comparación exige al menos `log₂(n!) = Ω(n log n)` comparaciones en el peor caso. Merge, heap y árbol balanceado alcanzan ese orden; quick lo alcanza en promedio, no en todo caso. La cota no afirma que toda entrada con duplicados cueste eso ni que un algoritmo gane siempre en tiempo real: accesos, copias y asignaciones importan.

**EN:** With `n` distinct values there are `n!` possible orders, and a binary comparison decision needs at least `log₂(n!) = Ω(n log n)` comparisons in the worst case. Merge, heap, and balanced-tree sorting attain that order; quick attains it on average, not always. The bound neither forces that cost on every duplicate-heavy input nor makes one algorithm always fastest: accesses, copies, and allocations matter.

## 🧩 Decisiones de diseño / Design decisions

| Decisión / Decision | Alternativa considerada / Alternative | Razón / Reason |
|---|---|---|
| Quick y heap mutan el `Array` recibido y devuelven esa misma identidad; merge y rojo-negro devuelven contenedores nuevos | Copiar siempre la entrada y devolver una copia | La especificación prefiere in-place para quick/heap y preservación de la entrada para merge/rojo-negro. Mutar evita una copia `O(n)` en los dos primeros y hace observable la propiedad mediante `===`. |
| `List` como salida de `red-black-tree-sort` | `Array` mutable | El recorrido in-order construye una secuencia nueva; `List` expresa que el resultado es inmutable y distinto de la entrada, y evita que el llamador mute la salida del árbol. |
| Suite única con subtests por algoritmo y por invariante | Un archivo de pruebas por algoritmo | Una sola suite permite compartir la tabla de casos y los verificadores de invariantes sin duplicar fixtures; `prove6` ejecuta el archivo y propaga cualquier fallo al proceso. |
| Superficie de prueba exportada con `is export(:TEST)` (Vía B) | Exportar las ayudas como API pública normal | Las ayudas `heap-build`, `sift-down` y `rb-*` son necesarias para verificar invariantes internas, pero no forman parte del contrato de dominio; la etiqueta `:TEST` las mantiene fuera de `use EfficientSort` sin `:TEST`. |
| Pivote central determinista en Hoare | Mediana de tres o pivote aleatorio | Es la referencia de la especificación; las alternativas son ejercicios del lector y no eliminan el peor caso. El pivote central permite razonar la partición sin estado aleatorio. |

## 🔀 Adaptaciones idiomáticas / Idiomatic adaptations

| Especificación / Specification | Adaptación / Adaptation | Justificación / Justification |
|---|---|---|
| `src/efficient_sort.ext` y `test/efficient_sort_test.ext` + `run_tests.ext` | `lib/EfficientSort.rakumod` y `t/efficient-sort-tests.rakutest`, ejecutados con `prove6` | `lib/` + `t/` es el layout que Rakudo y `prove6` descubren por defecto; no se añade un runner propio porque `prove6` ya agrega los `.rakutest` y propaga fallos. |
| Nombres `quick_sort`, `merge_sort`, `heap_sort`, `red_black_tree_sort` | `quick-sort`, `merge-sort`, `heap-sort`, `red-black-tree-sort` | Raku usa kebab-case para rutinas y métodos; el nombre canónico se conserva con el separador idiomático. |
| `absent` como ausencia conceptual | `Nil` (tipo indefinido) devuelto por las cuatro funciones y por las ayudas indexadas | `Nil` es la ausencia nativa de Raku y es distinguible de `[]`, `[0]` y `[-1]` con `.defined`; no se usa `-1` ni un booleano de éxito. No hizo falta `Option`/`Maybe`. |
| `if arr is absent return absent` antes de leer tamaño | `return Nil unless $arr.defined;` al inicio de cada función | La comprobación de ausencia precede a cualquier acceso a tamaño o contenido, como exige la especificación. |
| `swap(arr, i, j)` sobre un contenedor V1 | Intercambio por lista: `(@arr[$i], @arr[$j]) = (@arr[$j], @arr[$i])` | Raku soporta asignación múltiple sobre elementos de `Array`; no hay una primitiva `swap` de biblioteca y esta forma es la idiomática. |
| Nodo persistente inmutable del árbol | `class RedBlackNode` con atributos de solo lectura (`has Int $.key`, `has Bool $.is-red`…) y reconstrucción del camino | Raku permite clases con accessors públicos de solo lectura; la reconstrucción comparte subárboles intactos y evita mutar nodos ya publicados por los inspectores de prueba. |
| `sequence(size, 0)` y `result[k] = …` en `merge` | `my @result; @result.push(...)` y `@result.push(@left[$i++]) while …` | El `Array` de Raku crece de forma amortizada `O(1)`; la salida total sigue siendo `Θ(n)` y se evita preasignar con un valor centinela que podría confundirse con datos. |
| Helpers internos `heap_build`/`sift_down`/`llrb_insert`/`append_in_order` (Vía A) | Ayudas exportadas con `is export(:TEST)`: `heap-build`, `sift-down`, `rb-empty`, `rb-insert`, `rb-to-sequence`, `rb-root` y accessors de `RedBlackNode` | Las pruebas viven en un archivo separado y solo ven símbolos exportados; la Vía B autoriza declarar la superficie mínima de inspección. La lógica de verificación de invariantes permanece en `t/`. |

## 🚨 Indicadores de fallo / Failure indicators

| Operación / Operation | Situación de fallo / Failure situation | Indicador / Indicator | Ejemplo / Example |
|---|---|---|---|
| `quick-sort` | Entrada ausente | `Nil` | `quick-sort(Nil)` → `Nil` (`.defined` es `False`) |
| `merge-sort` | Entrada ausente | `Nil` | `merge-sort(Nil)` → `Nil` |
| `heap-sort` | Entrada ausente | `Nil` | `heap-sort(Nil)` → `Nil` |
| `red-black-tree-sort` | Entrada ausente | `Nil` | `red-black-tree-sort(Nil)` → `Nil` |
| Entrada ausente (`absent`) | Cualquiera de las cuatro operaciones | `Nil` (distinto de `[]` presente) | `quick-sort(Nil)` → `Nil`; `quick-sort([])` → `[]` presente |
| `heap-build`, `sift-down` | `arr` ausente o límites inválidos (`n < 1`, `n > elems`, `root < 0`, `root >= n`) | `Nil` | `sift-down([1, 2], 0, 0)` → `Nil` |
| `rb-insert` | `value` no entero (firma `Int:D`) | Error de tipo de Raku (no es caso del contrato) | — |

**ES:** El contrato no define excepciones de validación para las cuatro operaciones: la ausencia se comprueba con `.defined`, nunca por truthiness, para no confundir `[]`, `[0]` y `[-1]` con ausencia. `Nil` no colisiona con ninguna salida válida porque la salida siempre es una secuencia presente (`Array` o `List`).

**EN:** The contract defines no validation exceptions for the four operations: absence is checked with `.defined`, never by truthiness, so `[]`, `[0]`, and `[-1]` are not confused with absence. `Nil` collides with no valid output because the output is always a present sequence (`Array` or `List`).

## ✅ Cobertura de pruebas / Test coverage

**ES:** Agrupamiento: `unidad/variante → casos aplicables → grupo lógico → archivo/suite → runner`.

- `quick-sort` (in-place), `merge-sort` (copia), `heap-sort` (in-place) y `red-black-tree-sort` (copia) son **cuatro contratos** que comparten la tabla de casos de ordenamiento; cada uno tiene su grupo `"<algoritmo> sorting and ownership"` con un subtest por caso, más ausencia y aislamiento.
- El heap tiene un grupo propio de invariantes; el árbol, un grupo de invariantes, uno de aislamiento y uno de estructura de nodos.
- Todo vive en `t/efficient-sort-tests.rakutest`, ejecutado por `prove6`.

**EN:** Grouping: `unit/variant → applicable cases → logical group → file/suite → runner`.

- `quick-sort` (in-place), `merge-sort` (copy), `heap-sort` (in-place), and `red-black-tree-sort` (copy) are **four contracts** sharing the sorting-case table; each has a `"<algorithm> sorting and ownership"` group with one subtest per case, plus absence and isolation.
- The heap has its own invariant group; the tree has an invariant group, an isolation group, and a node-structure group.
- Everything lives in `t/efficient-sort-tests.rakutest`, run by `prove6`.

| Caso de la especificación / Specification case | Cubierto / Covered | Prueba / Test | Notas / Notes |
|---|---|:--:|---|
| Secuencia desordenada / Unordered sequence | Sí / Yes | `t/efficient-sort-tests.rakutest:12` | `[12, 11, 13, 5, 6, 7]` en los cuatro algoritmos; verifica orden, longitud, frecuencias y propiedad. |
| Secuencia con duplicados / Sequence with duplicates | Sí / Yes | `t/efficient-sort-tests.rakutest:17` | `[4, 10, 3, 5, 1, 4]`. |
| Todos iguales / All equal | Sí / Yes | `t/efficient-sort-tests.rakutest:22` | `[5, 5, 5]`. |
| Ascendente / Ascending | Sí / Yes | `t/efficient-sort-tests.rakutest:27` | `[1, 2, 3, 4, 5]`. |
| Ordenada inversamente / Reverse-ordered | Sí / Yes | `t/efficient-sort-tests.rakutest:32` | `[9, 8, 7, 6, 5, 4]`. |
| Tamaño impar y par / Odd and even sizes | Sí / Yes | `t/efficient-sort-tests.rakutest:37` | `[3, 1, 2]` y `[4, 2, 1, 3]`. |
| Con negativos / With negatives | Sí / Yes | `t/efficient-sort-tests.rakutest:42` | `[0, -5, 7, -2, 3]`. |
| Dos elementos / Two elements | Sí / Yes | `t/efficient-sort-tests.rakutest:47` | `[2, 1]`, `[1, 2]` y `[1, 1]`. |
| Negativos repetidos / Repeated negatives | Sí / Yes | `t/efficient-sort-tests.rakutest:52` | `[-1, 0, -1]`. |
| Un solo elemento y vacía / Single element and empty | Sí / Yes | `t/efficient-sort-tests.rakutest:57` | `[1]` y `[]`; el subtest de aislamiento comprueba además la regla de propiedad para vacío (`:201`). |
| Entrada ausente / Absent input | Sí / Yes | `t/efficient-sort-tests.rakutest:190` | `Nil` para los cuatro algoritmos, comprobado aparte de `[]`, `[0]` y `[-1]`. |
| Heap: padre >= hijos tras construir y tras cada extracción, sufijo ordenado, prefijo <= sufijo | Sí / Yes | `t/efficient-sort-tests.rakutest:216` | Siete entradas, pares e impares (`[4, 2, 1, 3]`, `[9, 8, 7, 6, 5, 4, 3]`, `[2, 1]`, `[1]`). |
| Árbol: invariantes tras cada inserción completa (orden ABB con límites, raíz negra, sin rojo-rojo, igual altura negra, contadores) | Sí / Yes | `t/efficient-sort-tests.rakutest:226` | Escenarios `[1, 2]`, `[3, 2, 1]`, `[3, 1, 2]`, `[1..7]`, `[7..1]`, `[2, 2, 1, 3, 2]`; el verificador está en `t/` (`:133`, `:152`). |
| Árbol: ausencia de enlaces rojos derechos (LLRB) | Sí / Yes | `t/efficient-sort-tests.rakutest:140` | Comprobado en `check-node` para cada nodo. |
| Inspección / helpers de paso (Vía B) | Sí / Yes | `t/efficient-sort-tests.rakutest:216`, `:226`, `:253`, `:261` | `heap-build`/`sift-down`, `rb-empty`/`rb-insert`/`rb-to-sequence`/`rb-root` y accessors de `RedBlackNode`. |

## ⚠️ Limitaciones conocidas / Known limitations

| Limitación / Limitación | Impacto / Impact | Alternativa o plan / Workaround or plan |
|---|---|---|
| El dominio es `Int` de Raku (enteros de precisión arbitraria), no un entero de tamaño fijo | No se observa desbordamiento, así que el caso de overflow no existe en este lenguaje | Es una diferencia de representación, no un defecto: la especificación no exige overflow. En lenguajes con enteros de tamaño fijo, ese caso se documenta allí. |
| Quick Sort con pivote central determinista conserva `O(n²)` en el peor caso | Entradas adversariales pueden ser más lentas que merge o heap | Es la cota de la especificación; mediana de tres o pivote aleatorio son alternativas del lector y no eliminan el peor caso. |

## 📝 Notas de implementación / Implementation Notes

- **ES:** **Mutabilidad y propiedad.** Los `Array` de Raku son mutables y se pasan por referencia. `quick-sort` y `heap-sort` reciben el `Array`, lo ordenan con asignación múltiple de elementos y devuelven `$arr`, la misma identidad (`===`). `merge-sort` y `red-black-tree-sort` no escriben en la entrada: construyen un `Array` o una `List` nuevos.
  **EN:** **Mutability and ownership.** Raku `Array`s are mutable and passed by reference. `quick-sort` and `heap-sort` receive the `Array`, sort it with multiple element assignment, and return `$arr`, the same identity (`===`). `merge-sort` and `red-black-tree-sort` never write to the input: they build a new `Array` or `List`.

- **ES:** **Ausencia.** Las cuatro funciones aceptan un parámetro `Mu` y comprueban `$arr.defined` antes de leer tamaño o contenido; devuelven `Nil` para ausencia. Asignar `Nil` a una variable la deja en su valor por defecto (`Any`), por eso la suite comprueba la ausencia sobre el resultado de la llamada (`ok(!sort(Nil).defined && sort(Nil) ~~ Nil)`).
  **EN:** **Absence.** The four functions take a `Mu` parameter and check `$arr.defined` before reading size or contents; they return `Nil` for absence. Assigning `Nil` to a variable leaves it at its default value (`Any`), which is why the suite checks absence on the call result (`ok(!sort(Nil).defined && sort(Nil) ~~ Nil)`).

- **ES:** **Recursión y pila.** `quick-sort-range` es recursivo solo sobre la partición menor e itera sobre la mayor, con pila `O(log n)`. `merge-sorted` es recursivo top-down con profundidad `O(log n)` y buffer `O(n)`. `sift-down` y `heap-build` son iterativos, sin pila adicional. La inserción LLRB es recursiva sobre la altura del árbol (`O(log(d + 1))`); Rakudo no garantiza TCO, pero la profundidad queda acotada por el balance, no por `n`.
  **EN:** **Recursion and stack.** `quick-sort-range` recurses only on the smaller partition and iterates over the larger, with `O(log n)` stack. `merge-sorted` is top-down recursive with `O(log n)` depth and an `O(n)` buffer. `sift-down` and `heap-build` are iterative, with no extra stack. LLRB insertion recurses along the tree height (`O(log(d + 1))`); Rakudo does not guarantee TCO, but depth is bounded by balance, not by `n`.

- **ES:** **Árbol persistente y nodos propios.** `RedBlackNode` tiene accessors de solo lectura (`key`, `count`, `is-red`, `left`, `right`). Cada rotación o cambio de colores reconstruye solo el camino afectado y comparte los subárboles intactos; los nodos publicados por `rb-root` no se mutan. `RBTree` es un contenedor opaco con `root`/`set-root`; `rb-empty` crea un árbol vacío y `rb-insert` repara y pinta la raíz de negro.
  **EN:** **Persistent tree and own nodes.** `RedBlackNode` has read-only accessors (`key`, `count`, `is-red`, `left`, `right`). Every rotation or colour flip rebuilds only the affected path and shares untouched subtrees; nodes exposed by `rb-root` are not mutated. `RBTree` is an opaque container with `root`/`set-root`; `rb-empty` creates an empty tree and `rb-insert` repairs and blackens the root.

- **ES:** **Superficie de prueba (Vía B).** Las ayudas `heap-build`, `sift-down`, `rb-empty`, `rb-insert`, `rb-to-sequence` y `rb-root` se exportan con `is export(:TEST)`. `sift-down` y `heap-build` validan límites antes de mutar y devuelven `Nil` ante una llamada inválida; `sift-down` exige `0 <= root < n <= elems`. La lógica que verifica las invariantes (orden con límites de ancestros, raíz negra, sin rojo-rojo, igual altura negra, contadores y ausencia de enlaces rojos derechos) vive en la suite, no en `src/`/`lib/`.
  **EN:** **Test surface (Path B).** The helpers `heap-build`, `sift-down`, `rb-empty`, `rb-insert`, `rb-to-sequence`, and `rb-root` are exported with `is export(:TEST)`. `sift-down` and `heap-build` validate bounds before mutating and return `Nil` on an invalid call; `sift-down` requires `0 <= root < n <= elems`. The invariant-checking logic (ancestor-bounded order, black root, no red-red links, equal black height, counts, and no right-leaning red links) lives in the suite, not in `src/`/`lib/`.

- **ES:** **Organización de pruebas.** Una sola suite con subtests: cuatro grupos de contrato, uno de heap, uno de árbol, uno de aislamiento y uno de nodos. Cada caso usa fixtures aislados (`my Int @input = …`) para que la mutación in-place no contamine otros casos. `prove6` ejecuta el archivo y devuelve el código de salida del proceso.
  **EN:** **Test organization.** A single suite with subtests: four contract groups, one heap group, one tree group, one isolation group, and one node group. Every case uses isolated fixtures (`my Int @input = …`) so in-place mutation cannot leak into other cases. `prove6` runs the file and propagates the process exit code.

- **ES:** **Costes de almacenamiento.** Quick y heap no asignan un buffer auxiliar (`O(1)` extra); merge asigna `O(n)` en buffers de fusión; el árbol asigna `O(d)` nodos y `O(n)` en la salida. El resultado del árbol es una `List` nueva; el de merge, un `Array` nuevo.
  **EN:** **Storage costs.** Quick and heap allocate no auxiliary buffer (`O(1)` extra); merge allocates `O(n)` in merge buffers; the tree allocates `O(d)` nodes and `O(n)` in the output. The tree's result is a new `List`; merge's is a new `Array`.

**ES:** Este proyecto también está implementado en otros lenguajes. Explora el repositorio principal para consultar las demás versiones.

**EN:** This project is also implemented in other languages. Explore the main repository to see the other versions.

## 🔍 Checklist de validación / Validation checklist

- [x] **ES:** La suite nativa se ejecutó y su salida real está copiada en este README. / **EN:** The native suite ran and its real output is copied in this README.
- [x] **ES:** _Algoritmos y operaciones_ incluye explicación teórica (idea, invariantes, terminación, coste) y ejemplo razonado para un módulo de Core. / **EN:** _Algorithms & Operations_ includes theoretical explanation (idea, invariants, termination, cost) and a worked example for a Core module.
- [x] **ES:** Cada caso de la especificación tiene su fila en _Cobertura de pruebas_ (o `Omitido` con razón). / **EN:** Every specification case has its row in _Test coverage_ (or `Omitted` with a reason).
- [x] **ES:** Cada desviación del pseudocódigo, representación o ubicación esperada está en _Adaptaciones idiomáticas_. / **EN:** Every deviation from pseudocode, representation, or expected location is in _Idiomatic adaptations_.
- [x] **ES:** Cada operación con fallo posible y coste real/mutabilidad está en _Indicadores de fallo_ y _Algoritmos y operaciones_. / **EN:** Every fallible operation and actual cost/mutability is in _Failure indicators_ and _Algorithms & Operations_.
- [x] **ES:** No hay rutas absolutas del autor, credenciales ni salidas inventadas. / **EN:** No author absolute paths, credentials, or invented outputs.
- [x] **ES:** Los enlaces relativos resuelven dentro del repositorio y el documento es bilingüe. / **EN:** Relative links resolve inside the repository and the document is bilingual.
- [x] **ES:** Ninguna sección repite en bloque lo que ya dice la especificación. / **EN:** No section copies the specification verbatim.

## 📚 Referencias / References

| Tipo / Kind | Referencia / Reference |
|---|---|
| Especificación / Specification | [`08_Efficient_Sort.md`](../../../../docs/core/algorithms/08_Efficient_Sort.md) |
| Guía por familias / Family guide | [`implementations/08_Efficient_Sort.md`](../../../../docs/implementations/08_Efficient_Sort.md) |
| Primera base del lenguaje / First language reference | [`data_structures_basics`](../data_structures_basics/README.md) |
| Segunda base del lenguaje / Second language reference | [`numbers`](../../foundations/numbers/README.md) |
| Guía de inicialización / Initialisation guide | [`00_Project_Initialization_Guide.md`](../../../../docs/core/00_Project_Initialization_Guide.md) |
| Adaptaciones idiomáticas / Idiomatic adaptations | [`AGENT_Template.md`](../../../../docs/AGENT_Template.md) |
| Validación de la documentación / Documentation validation | [`WORKFLOW.md`](../../../../docs/WORKFLOW.md) |
| Documentación oficial de Raku / Official Raku documentation | [Modules](https://docs.raku.org/language/modules), [Array](https://docs.raku.org/type/Array), [Classes and objects](https://docs.raku.org/language/classtut) |
