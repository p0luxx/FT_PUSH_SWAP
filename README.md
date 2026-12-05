*Este proyecto ha sido creado como parte del currículo de 42 por smilitar, gorkgall.*

---

# ft_push_swap 🔄

Ordenamiento de pilas con operaciones limitadas. Implementación en C con varias estrategias de ordenación y un modo adaptativo que elige la más adecuada según el nivel de desorden del input. Incluye el **bonus `checker`**.

---

## Descripción

**ft_push_swap** es un proyecto del currículo de 42 cuyo objetivo es ordenar una lista de números enteros utilizando únicamente dos pilas (`a` y `b`) y un conjunto restringido de operaciones. El reto no es solo ordenar, sino hacerlo en el **mínimo número de movimientos posible**.

El programa recibe una secuencia de enteros como argumentos y escribe por la salida estándar la lista de operaciones necesarias para dejar la pila `a` ordenada (de menor a mayor, con el menor en el tope) y la pila `b` vacía.

### Operaciones permitidas

| Operación | Efecto |
|-----------|--------|
| `sa` / `sb` / `ss` | Intercambia los dos primeros elementos del tope de `a`, `b`, o ambos |
| `pa` / `pb` | Mueve el elemento del tope de `b` → `a`, o de `a` → `b` |
| `ra` / `rb` / `rr` | Rota hacia arriba: el tope pasa al fondo en `a`, `b`, o ambos |
| `rra` / `rrb` / `rrr` | Rota hacia abajo: el fondo pasa al tope en `a`, `b`, o ambos |

### Características principales

- Código modular en C, organizado por responsabilidades y conforme a la Norminette
- Tres estrategias de ordenación + un caso optimizado para 2–5 elementos
- Modo adaptativo que mide el desorden del input y elige estrategia
- Modo benchmark (`--bench`) con métricas por estrategia y por operación
- Validación de entradas: no numéricos, overflow de `int`, duplicados y flags inválidos
- Pilas implementadas como lista doblemente enlazada (acceso O(1) a tope y fondo)
- Bonus: programa `checker` que valida una secuencia de operaciones

---

## Instrucciones

### Requisitos

- `cc` (gcc o clang)
- Linux o macOS
- `make`

### Compilación

```bash
make          # compila push_swap
make bonus    # compila checker
make clean    # elimina los objetos (build/)
make fclean   # elimina objetos y ejecutables
make re       # recompila desde cero
```

Los objetos se generan en `build/obj/`, replicando la estructura de carpetas del código fuente.

### Ejecución

```bash
# Uso básico (modo adaptativo por defecto)
./push_swap 3 1 2
./push_swap "5 2 8 1 9"

# Forzar una estrategia
./push_swap --simple   3 1 2
./push_swap --medium   "5 2 8 1 9"
./push_swap --complex  42 7 3 19 1
./push_swap --adaptive 42 7 3 19 1

# Benchmark (estadísticas por stderr; combinable con una estrategia)
./push_swap --bench 3 1 2
./push_swap --simple --bench 3 1 2
```

Ante cualquier entrada inválida el programa escribe `Error` por la salida de error y termina con código 1.

### Verificación con `checker` (bonus)

`checker` lee las operaciones por la entrada estándar, las aplica sobre la pila y responde `OK` si `a` queda ordenada y `b` vacía, o `KO` en caso contrario.

```bash
make bonus
ARG="3 2 1 4 5"
./push_swap $ARG | ./checker $ARG
# OK
```

### Prueba con números aleatorios

```bash
ARG=$(shuf -i 0-9999 -n 500 | tr '\n' ' ')
./push_swap $ARG | ./checker $ARG     # OK
./push_swap $ARG | wc -l              # número de operaciones
```

---

## Algoritmos

### 0. Casos pequeños (2–5 elementos) — `ft_sort_small`

Todas las estrategias delegan en este caso cuando la pila tiene 5 elementos o menos. Ordena 3 elementos con un máximo de 2 operaciones y, para 4–5, empuja los mínimos a `b`, ordena los 3 restantes y los devuelve.

### 1. Simple (`--simple`) — O(n²)

**Descripción:** ordenación por selección. En cada paso localiza el mínimo de `a`, lo sube al tope por el camino más corto (`ra` o `rra`) y lo empuja a `b`. Al terminar, devuelve todo a `a` con `pa`, ya ordenado.

**Cuándo:** inputs pequeños o casi ordenados (desorden < 20 %).

### 2. Medium (`--medium`) — O(n√n)

**Descripción:** normaliza los valores a índices `0..n-1` y los divide en *chunks* de tamaño ~√n. Envía a `b` los elementos chunk a chunk y después los devuelve a `a` subiendo en cada paso el máximo de `b` por la rotación más barata.

**Por qué funciona:** agrupar elementos cercanos en su posición final amortiza el coste de las rotaciones; el tamaño ~√n equilibra el número de chunks (rotaciones en `a`) con el tamaño de cada uno (rotaciones en `b`).

**Cuándo:** desorden moderado (20 %–50 %).

### 3. Complex (`--complex`) — O(n log n)

**Descripción:** Radix sort LSD en base 2. Tras normalizar los valores a índices, recorre los bits de menor a mayor peso: los elementos con el bit a 0 se envían a `b` y los que lo tienen a 1 se rotan en `a`; después se devuelven todos a `a`.

**Por qué funciona:** el número de pasadas es log₂(n) y cada una cuesta O(n) operaciones, de forma predecible e independiente del rango de valores.

**Cuándo:** desorden alto (≥ 50 %) o inputs grandes.

### 4. Adaptativo (`--adaptive`, por defecto)

Antes de ordenar, calcula el **desorden** como la proporción de pares invertidos respecto al total de pares (0.0 = ordenado, 1.0 = totalmente invertido):

```
disorder < 0.2   →  simple
disorder < 0.5   →  medium
disorder ≥ 0.5   →  complex
```

Si la entrada ya está ordenada, no se imprime ninguna operación.

### Resultados orientativos

| Tamaño | Operaciones (aprox., input aleatorio) |
|--------|---------------------------------------|
| 3 | ≤ 2 |
| 5 | ≤ 10 |
| 100 | ~700 |
| 500 | ~6000 |

---

## Estructura del proyecto

```
ft_push_swap/
├── Makefile
├── README.md
├── include/
│   ├── push_swap.h              # Estructuras (t_stack, t_node, t_flags, t_bench…) y prototipos
│   ├── checker_bonus.h          # Prototipos del checker
│   ├── libft.h
│   └── ft_printf.h
│
├── src/
│   ├── core/                    # Punto de entrada y orquestación
│   │   ├── push_swap.c          # main, selección de estrategia, salida del benchmark
│   │   ├── ft_flags.c           # Parseo y validación de flags
│   │   ├── ft_bench.c           # Cálculo del desorden e inicialización de métricas
│   │   └── ft_error.c           # Gestión de errores y liberación de memoria
│   │
│   ├── parsing/                 # Validación de la entrada
│   │   ├── ft_validate_inputs.c # Recorre argv, separa flags y números
│   │   ├── ft_check_argv.c
│   │   ├── ft_is_num.c
│   │   ├── ft_atol.c            # Conversión con detección de overflow
│   │   └── ft_has_duplicates.c
│   │
│   ├── stack/                   # Pila como lista doblemente enlazada
│   │   ├── ft_init_stack.c
│   │   ├── ft_add_node.c
│   │   ├── ft_is_sorted.c
│   │   └── ft_lst*.c
│   │
│   ├── moves/                   # Operaciones sobre las pilas
│   │   ├── ft_swap.c            # sa, sb, ss
│   │   ├── ft_push.c            # pa, pb
│   │   ├── ft_rotate.c          # ra, rb, rr
│   │   ├── ft_rrotate.c         # rra, rrb, rrr
│   │   └── record_operation.c   # Registro e impresión de operaciones
│   │
│   └── algorithms/
│       ├── ft_sort_small.c      # 2–5 elementos
│       ├── ft_sort_simple.c     # Selección — O(n²)
│       ├── ft_sort_medium*.c    # Chunks — O(n√n)
│       ├── ft_sort_complex*.c   # Radix LSD — O(n log n)
│       └── ft_sort_adaptative.c # Selector por desorden
│
├── bonus/
│   ├── checker_bonus.c
│   └── checker_utils_bonus.c
│
└── lib/                         # Código reutilizado de proyectos anteriores
    ├── libft/                   # ft_split, ft_str*, ft_mem*, ft_put*_fd…
    └── ft_printf/
```

---

## Recursos

- [Push Swap: a project about sorting algorithms — Jamie Dawson (Medium)](https://medium.com/@jamiedawson/push-swap-a-project-about-sorting-algorithms-d0b7b4f1c11b)
- [push_swap_visualizer](https://github.com/o-reo/push_swap_visualizer) — visualizador gráfico de las operaciones
- [Radix sort — Wikipedia](https://en.wikipedia.org/wiki/Radix_sort)
- [Counting Inversions — GeeksforGeeks](https://www.geeksforgeeks.org/counting-inversions/) — base de la métrica de desorden
- [Norminette](https://github.com/42School/norminette)

### Uso de Inteligencia Artificial

Durante el desarrollo se utilizó Claude (Anthropic) como herramienta de apoyo:

- **Estructura de datos:** comparación entre lista doblemente enlazada y arrays para las pilas.
- **Algoritmos:** contraste de complejidades y razonamiento sobre los umbrales del modo adaptativo.
- **Depuración:** casos límite de overflow, números negativos y duplicados.
- **Documentación:** redacción de este README a partir del código fuente.

La IA no generó código fuente incluido en el proyecto; su papel fue consultivo y de documentación.

---

## Autores

| Login | Área principal |
|-------|----------------|
| **smilitar** | Parseo de flags, validación de inputs, orquestación |
| **gorkgall** | Estructuras de datos, lista enlazada, control general |

---

*Proyecto desarrollado en 42 Barcelona · Mayo 2026 · Norminette ✅*
